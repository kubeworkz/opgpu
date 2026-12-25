#!/usr/bin/env python3
"""Scan the repository for Spanish text and mojibake markers.

Usage:
    python tools/check_spanish.py            # summary + list of hits
    python tools/check_spanish.py --quiet    # summary only
    python tools/check_spanish.py --all      # include intentional exceptions

Exit code 1 when hits remain (outside the intentional-exception list), else 0.
The heuristic is the same one used for TRANSLATION_PLAN_EN.md:
  * files with Spanish function-word ratio > 0.12, or
  * files with more than 5 Spanish accented/special characters, or
  * files with mojibake tokens, or
  * files with a Spanish file name, or
  * .wiki files with wiki link targets that contain Spanish words or accents.

Intentional exceptions (excluded unless --all):
  * docs/GLOSSARY_EN.md (contains Spanish source terms)
  * TRANSLATION_PLAN_EN.md (contains Spanish examples and the glossary)
  * tools/check_spanish.py (this script)
  * baseline/ (snapshot data)
  * Spanish originals kept for filed prior-art disclosures (listed in EXCEPTIONS).
"""
from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

TEXT_EXT = {".md", ".py", ".wiki", ".txt", ".c", ".cpp", ".v", ".json", ".csv", ".cff", ".svg"}

EXCEPTIONS = {
    "docs/GLOSSARY_EN.md",
    "TRANSLATION_PLAN_EN.md",
    "tools/check_spanish.py",
    # Filed Spanish originals of legal/prior-art documents (English copies are *_EN.md)
    "PUBLIC_DOMAIN_DEDICATION.md",
    "LEGAL_REVIEW_AND_DEFENSIVE_PUBLICATION.md",
    "DEFENSIVE_DISCLOSURES/DISCLOSURE_CONSOLIDADA_v0.8.md",
    "DEFENSIVE_DISCLOSURES/DISCLOSURE_G2_Membrane_EO_Fast.md",
    "DEFENSIVE_DISCLOSURES/DISCLOSURE_G3_Membrane_PCM_EO.md",
    "DEFENSIVE_DISCLOSURES/DISCLOSURE_H1_Membrane_Brush_NV.md",
    "DEFENSIVE_DISCLOSURES/DISCLOSURE_H3_Open_WDM-PCM.md",
    "DEFENSIVE_DISCLOSURES/DISCLOSURE_H4_Volumetric_Tensor_Membrane.md",
    "DEFENSIVE_DISCLOSURES/DISCLOSURE_TRANSCEPTOR_PCIE5_Y_GPIO.md",
    # Archived TDCommons submission confirmation record; original filename kept
    "DEFENSIVE_DISCLOSURES/TDCommons_Confirmation_v1_Transceptor_GPIO.txt",
}
EXCEPTION_DIRS = ("baseline/",)

SP_WORDS = re.compile(
    r"\b(el|la|los|las|de|del|que|para|con|por|una|un|es|son|como|se|su|sus|entre|desde|"
    r"hasta|pero|más|sin|sobre|este|esta|estos|estas|arquitectura|memoria|óptica|vóxel|"
    r"capa|capas|simulación|diseño|modelo|resultado|figura|tabla|fuente|datos)\b",
    re.I,
)
NON_ASCII_ES = re.compile(r"[áéíóúñÁÉÍÓÚÑ¿¡üï]")
MOJIBAKE = re.compile(r"Ã[\u0080-\u00bf\u2018-\u203a\u0152-\u0178]|Â[\u0080-\u00bf\u2018-\u203a\u0152-\u0178]|â€|â†|Î”|Î»|Ï†|Â°|Â·|Â±|Âµ")
SP_FILENAME = re.compile(
    r"(ARQUITECTURA|ANALISIS|ESTADO|SINTESIS|Diseno|Cursos|TRANSCEPTOR|UTILIDAD|Presentacion|"
    r"Codigo|Especificacion|Esquema|RIESGOS|Pagina|Derivados|_es\b)", re.I
)
WIKI_LINK = re.compile(r"\[\[([^\]|#]+)(?:#[^\]|]*)?(?:\|[^\]]*)?\]\]")
SPANISH_WIKI_WORDS = {
    "azobenceno", "espiropirano", "cobre", "grafeno", "parileno", "ultravioleta",
    "viscosidad", "evanescente", "coseno", "flotante", "metilmetacrilato",
    "polimetilmetacrilato", "dimetilsiloxano", "polidimetilsiloxano",
    "etilendioxitiofeno", "proyecto", "derivados", "página",
    "categoría", "técnica", "tecnología", "fotónica", "óptica", "vóxel",
    "arquitectura", "memoria", "modelo", "simulación", "diseño", "dispositivo",
    "sistema", "energía", "materiales", "proceso", "capas", "capa",
    "estado", "avance", "máximo", "riesgos", "estrategia", "análisis",
    "transceptor", "estándar", "especificación", "página", "categoría",
}


def is_exception(rel: str) -> bool:
    if rel in EXCEPTIONS:
        return True
    return any(rel.startswith(d) for d in EXCEPTION_DIRS)


def wiki_spanish_targets(text: str):
    """Return wiki link targets that look Spanish (accented or Spanish word)."""
    found = []
    for m in WIKI_LINK.finditer(text):
        tgt = m.group(1).strip()
        clean = tgt.replace("Pérot", "").replace("PÉROT", "")
        words = re.findall(r"[A-Za-zÀ-ÿ]+", clean)
        if NON_ASCII_ES.search(clean) or any(
            w.lower() in SPANISH_WIKI_WORDS for w in words
        ):
            found.append(tgt)
    return found


def score_text(text: str):
    words = re.findall(r"[A-Za-zÁÉÍÓÚÑáéíóúñü]+", text)
    if len(words) < 20:
        return None
    hits = sum(1 for w in words if SP_WORDS.fullmatch(w))
    ratio = hits / len(words)
    # Proper names such as Fabry-Perot are not Spanish text.
    nonascii = len(NON_ASCII_ES.findall(text.replace("Pérot", "").replace("PÉROT", "")))
    lines = text.count("\n") + 1
    return ratio, nonascii, lines


def scan(include_all: bool = False):
    hits = []
    for p in sorted(ROOT.rglob("*")):
        if not p.is_file() or p.suffix.lower() not in TEXT_EXT:
            continue
        rel = p.relative_to(ROOT).as_posix()
        if ".git/" in rel or p.parts[0] == ".git" or "__pycache__" in rel:
            continue
        if not include_all and is_exception(rel):
            continue
        try:
            text = p.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        s = score_text(text)
        moji = len(MOJIBAKE.findall(text))
        sp_name = bool(SP_FILENAME.search(p.name))
        wiki = len(wiki_spanish_targets(text)) if p.suffix.lower() == ".wiki" else 0
        if not s:
            if moji or sp_name or wiki:
                lines = text.count("\n") + 1
                hits.append((rel, 0, lines, moji, sp_name, wiki))
            continue
        ratio, nonascii, lines = s
        if ratio > 0.12 or nonascii > 5 or moji or sp_name or wiki:
            hits.append((rel, ratio, lines, moji, sp_name, wiki))
    return hits


def main() -> int:
    quiet = "--quiet" in sys.argv
    include_all = "--all" in sys.argv
    hits = scan(include_all)
    moji_files = sum(1 for h in hits if h[3] > 0)
    print(f"Spanish/mojibake scan: {len(hits)} file(s) flagged, {moji_files} with mojibake tokens")
    if not quiet:
        for rel, ratio, lines, moji, sp_name, wiki in hits:
            flags = []
            if ratio > 0.12:
                flags.append(f"es_ratio={ratio:.2f}")
            if moji:
                flags.append(f"mojibake={moji}")
            if sp_name:
                flags.append("spanish_filename")
            if wiki:
                flags.append(f"wiki_es={wiki}")
            print(f"  {lines:6d}L  {' '.join(flags):32s} {rel}")
    return 1 if hits else 0


if __name__ == "__main__":
    sys.exit(main())
