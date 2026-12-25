#!/usr/bin/env python3
"""Integrated architecture operating envelope and recommendations (conceptual).
Combines S1 (link/thermal duty-layout), S2 (profiles), S3 (OpenVINO partition/queues),
and S4 (yield/cost overhead) to suggest architecture choices by candidate/profile.
No measurements; for planning only.
"""
from __future__ import annotations
import csv, json, os, math
OUT='outputs'; FIG='figures'; os.makedirs(OUT,exist_ok=True); os.makedirs(FIG,exist_ok=True)

def load_json(p):
    with open(p,encoding='utf-8') as f: return json.load(f)

def max_duty_from_sweep(path):
    # returns {(cand,layout): {'nom':x,'worst':y}}
    res={}
    with open(path,newline='',encoding='utf-8') as f:
        for r in csv.DictReader(f):
            k=(r['candidate'], r['layout']); d=float(r['duty_cycle'])
            fn = str(r.get('feasible_nominal','')).lower() in ('true','1','sí','si')
            fw = str(r.get('feasible_worst_case','')).lower() in ('true','1','sí','si')
            if k not in res: res[k]={'nom':0.0,'worst':0.0}
            if fn: res[k]['nom']=max(res[k]['nom'], d)
            if fw: res[k]['worst']=max(res[k]['worst'], d)
    return res

S1 = load_json(os.path.join(OUT,'s1_link_thermal.json'))
S2 = load_json(os.path.join(OUT,'s2_system_profiles.json'))
S3 = load_json(os.path.join(OUT,'s3_pcie_openvino.json'))
S4 = load_json(os.path.join(OUT,'s4_cost_overhead.json'))
duty = max_duty_from_sweep(os.path.join(OUT,'s1_layout_duty.csv')) if os.path.exists(os.path.join(OUT,'s1_layout_duty.csv')) else {}

# S3 partition summary: best recommended coverage per graph among C/D (near-term) and A (target)
part = S3.get('openvino_partition_results', [])
def part_pick(graph, routes):
    rows=[r for r in part if r['graph']==graph and r['route'] in routes]
    if not rows: return None
    return max(rows, key=lambda r: r['offload_coverage'])
graphs=['CNN_inference','Transformer_encoder_block','MLP_classifier']

CANDS = {r['key']: r for r in S1.get('candidates',[])}
S4rows = {r['key']: r for r in S4.get('rows',[])}

# reference reconfig capability proxy from candidate type (conceptual)
RECONFIG = {
    'H3': {'class':'PCM NV (slow write)','reconfig_s':2e-5,'nv':True},
    'G2': {'class':'EO-tuned fast','reconfig_s':1e-10,'nv':False},
    'G3': {'class':'PCM+EO hybrid','reconfig_s':5e-10,'nv':True},
    'H1': {'class':'3D NV (PCM/VO2)','reconfig_s':1e-9,'nv':True},
    'H4': {'class':'3D tensor (mixed)','reconfig_s':5e-10,'nv':True},
}

profiles = S2.get('profiles',{})
# base per-tile effective capacity proxy (from S4 tops_effective for a module class) scaled to profile needs
# use S4 effective tops as module-level reference and compare to S2 targets
rows=[]
for ck in ['H3','G2','G3','H1','H4']:
    s4 = S4rows.get(ck,{})
    s1 = CANDS.get(ck,{})
    link_ok = s1.get('link_feasible', False)
    link_margin = s1.get('link_margin_db')
    recal = s1.get('recalibrated') or {}
    therm_nom = recal.get('thermal_feasible_nominal', s1.get('thermal_feasible_nominal'))
    therm_worst = recal.get('thermal_feasible_worst_case', s1.get('thermal_feasible_worst_case'))
    tops_eff = s4.get('tops_effective', 0)
    mem_eff = s4.get('mem_effective_mb', 0)
    ret = s4.get('net_capacity_retention_tops', 0)
    e_over = s4.get('energy_overhead_factor', 1.0)
    l_over = s4.get('latency_overhead_factor', 1.0)
    # layout recommendation
    best_layout='baseline'; best_dw=0.0
    for lay in ['spread_out','baseline','compact']:
        dk = duty.get((ck,lay))
        if dk and dk['worst']>=best_dw:
            best_dw=dk['worst']; best_layout=lay
    max_dn = duty.get((ck,best_layout),{}).get('nom', 0.0)
    max_dw = duty.get((ck,best_layout),{}).get('worst', 0.0)
    # reconfig/write budget proxy (higher duty allowed => more write/reconfig scheduling headroom for PCM)
    write_budget = 'high' if max_dw>=0.12 else ('medium' if max_dw>=0.08 else ('low' if max_dw>0 else 'n/a'))
    for pk, pv in profiles.items():
        tgt_tops = (pv.get('targets') or {}).get('tops', 0)
        tgt_lat = (pv.get('targets') or {}).get('latency_ms', 0)
        # modules needed (rough) to meet profile target tops with effective module tops
        mods = math.ceil(tgt_tops / tops_eff) if tops_eff>0 else None
        tops_fit = (tops_eff >= tgt_tops) or (mods is not None and mods <= (1 if pk=='edge' else (4 if pk=='ws' else 16)))
        # profile fit heuristic
        score = 0.0
        if link_ok: score += 0.2
        if therm_nom: score += 0.2
        elif max_dn>0: score += 0.1
        if therm_worst or max_dw>=0.08: score += 0.15
        elif max_dw>0: score += 0.08
        # performance fit
        if tops_fit: score += 0.2
        elif tops_eff>=0.5*tgt_tops: score += 0.1
        # memory/persistence fit
        if RECONFIG[ck]['nv']: score += 0.1
        if pk=='edge' and ck in ('H3','G3','G2'): score += 0.05
        if pk=='ws' and ck in ('H3','G3','G2','H1'): score += 0.03
        if pk=='dc' and ck in ('H1','H4','G3'): score += 0.05
        # yield/cost simplicity
        score += 0.1 * min(1.0, ret/0.9)
        fit = 'high' if score>=0.75 else ('medium' if score>=0.55 else 'low')
        # OV route suggestion
        if pk=='edge': ov='C/D (heterogeneous/compiled)'
        elif pk=='ws': ov='C/D initial → B/A with maturity'
        else: ov='B/A target (with C fallback in mixed subgraphs)'
        # architecture suggestion
        if ck in ('H3','G3'):
            arch='Modular 2.5D (WDM/membrane tiles), OMCC sequencing, PCIe+OpenCL ICD; NV weights in PCM, thermal control by duty/layout'
        elif ck=='G2':
            arch='High-speed 2.5D EO (less NV), M2/M3 buffers and refresh; ideal for dynamic reconfiguration with EO thermal management'
        else:
            arch='Hierarchically partitioned 3D, spread-out + manifold/thermal vias, OMCC redundancy/remapping, gradual integration from 2.5D'
        rows.append({
            'candidate': ck, 'profile': pk, 'fit': fit, 'fit_score': round(score,3),
            'link_feasible': link_ok, 'link_margin_db': link_margin,
            'thermal_nominal': bool(therm_nom), 'thermal_worst_case': bool(therm_worst),
            'recommended_layout': best_layout, 'max_duty_nominal': max_dn, 'max_duty_worst': max_dw,
            'write_reconfig_budget': write_budget,
            'module_tops_effective': tops_eff, 'module_mem_effective_mb': mem_eff,
            'profile_target_tops': tgt_tops, 'modules_est_for_target': mods,
            'capacity_retention': ret, 'energy_overhead_x': e_over, 'latency_overhead_x': l_over,
            'reconfig_class': RECONFIG[ck]['class'], 'nonvolatile': RECONFIG[ck]['nv'],
            'suggested_openvino_route': ov, 'architecture_recommendation': arch,
        })

# OV coverage summary for report
ov_summary=[]
for g in graphs:
    a=part_pick(g,['A_native']); c=part_pick(g,['C_hetero']); d=part_pick(g,['D_compiled'])
    ov_summary.append({'graph':g,'A':a and a['offload_coverage'],'C':c and c['offload_coverage'],'D':d and d['offload_coverage']})

out={'rows':rows,'openvino_graph_coverage':ov_summary,
     'disclaimer':'Conceptual integrated envelope from S1-S4 outputs (no measurements). Scores/fit are planning heuristics, not signoff.'}
with open(os.path.join(OUT,'architecture_operating_envelope.json'),'w',encoding='utf-8') as f: json.dump(out,f,indent=2,ensure_ascii=False)
cols=list(rows[0].keys())
with open(os.path.join(OUT,'architecture_operating_envelope.csv'),'w',newline='',encoding='utf-8') as f:
    w=csv.DictWriter(f,fieldnames=cols); w.writeheader(); w.writerows(rows)

# markdown report
md=['# Integrated operating envelope and architecture suggestions (S1–S4, conceptual)','',
    '> Combines S1 (link/thermal, duty/layout), S2 (profiles), S3 (OpenVINO queues/partition) and S4 (yield/cost). Planning, not measurements or signoff.','',
    '## Summary by candidate and profile','',
    '| Candidate | Profile | Fit | Score | Layout | Max duty nom | Max duty worst | Module eff. TOPS | Target TOPS | Est. modules | Retention | Write/reconfig budget | OpenVINO route |',
    '|---|---|---|---:|---|---:|---:|---:|---:|---:|---:|---|---|']
for r in rows:
    md.append(f"| {r['candidate']} | {r['profile']} | {r['fit']} | {r['fit_score']} | {r['recommended_layout']} | {r['max_duty_nominal']} | {r['max_duty_worst']} | {r['module_tops_effective']} | {r['profile_target_tops']} | {r['modules_est_for_target']} | {r['capacity_retention']} | {r['write_reconfig_budget']} | {r['suggested_openvino_route']} |")

md+=['','## OpenVINO coverage per graph (key routes, S3)','',
     '| Graph | A (native, target) | C (heterogeneous, near term) | D (compiled, near term) |',
     '|---|---:|---:|---:|']
for o in ov_summary:
    md.append(f"| {o['graph']} | {o['A']} | {o['C']} | {o['D']} |")

# recommendations
md+=['','## Architecture suggestions based on calculations','']
recs=[
 ('**Recommended base (lowest risk, open): H3 2.5D (A1+G1+B3)**','Edge/workstation: 1 H3-class module (3.01 eff. TOPS, 138 MB eff.) covers S2 targets with margin; use baseline/spread-out layout and OMCC with write duty ≤0.12 (safe worst case)–0.18 (nominal) to respect VO₂. NV persistence in PCM + G1 passives favor open access and stability; initial OpenVINO C/D route.'),
 ('**Performance/BW with NV balance: G3 2.5D (PCM+EO)**','When higher BW/TOPS (workstation/datacenter) with NV is required: G3 offers 4.45 eff. TOPS and better density (0.125 eff. TOPS/cm²) with low overhead; requires PCM/EO thermal co-management and spread-out layout for duty headroom. Evolve to B/A routes.'),
 ('**Fast reconfiguration (no strong NV): G2 EO**','For dynamic workloads where reconfiguration speed matters more than persistence, use G2 with M2–M3 buffers/refresh and heterogeneous partitioning (fallback for persistent state if applicable).'),
 ('**Capacity/scaling (high risk, controlled): H1/H4 3D**','For datacenter/capacity: H1/H4 reach higher effective TOPS/Mem per module after optimization but require hierarchical partitioning, spread-out layout, manifold/thermal vias, 22–26% redundancy, and OMCC remapping. Introduce gradually on a validated 2.5D base (E2→E4).'),
 ('**Common platform and software**','Keep a common PCIe/DMA/MSI-X + OpenCL ICD interface; partition graphs (CNN/MLP favorable in C/D, transformer with more fallback until A/B matures). Use deep queues, batching, and coalescing to sustain throughput (S3).'),
 ('**Thermal/reliability (enabling condition)**','OMCC sequencing and per-layout duty limits are mandatory in PCM candidates; co-optimize redundancy with effective retention (S4) and closed-loop calibration.'),
]
for t,b in recs:
    md.append(f"### {t}")
    md.append(b); md.append('')

md+=['## Additional feasible simulations (no new measurements)','',
     '- **Transient 3D thermal FEM** (external tool) calibrated with real layout: close VO₂/ring margins and write density.',
     '- **Noise/E-O-O/E and quantization model** coupled to S1 margins: estimate effective accuracy vs bit-depth and optical power.',
     '- **OpenCL/ICD runtime functional simulator + real graph partitioning** (traces): validate fallback, queue latency, and effective BW (extends S3).',
     '- **Temporal reliability/endurance sweep** with M2 refresh rates and write-rate limited by thermal duty (extends P2/S4).',
     '- **Multi-objective optimization (Pareto cost/TOPS/W/retention)** using `objective_combo_analysis` + S4 cost for per-profile configuration selection.','']

with open(os.path.join(OUT,'architecture_operating_envelope.md'),'w',encoding='utf-8') as f: f.write('\n'.join(md)+'\n')

try:
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    cands=['H3','G2','G3','H1','H4']; profs=['edge','ws','dc']
    fig,ax=plt.subplots(figsize=(7.5,3.8))
    for pk,marker in [('edge','o'),('ws','s'),('dc','^')]:
        xs=[next(r['capacity_retention'] for r in rows if r['candidate']==c and r['profile']==pk) for c in cands]
        ys=[next(r['fit_score'] for r in rows if r['candidate']==c and r['profile']==pk) for c in cands]
        ax.scatter(xs,ys,label=pk,marker=marker)
        for i,c in enumerate(cands): ax.annotate(c,(xs[i],ys[i]),fontsize=7,xytext=(3,3),textcoords='offset points')
    ax.set_xlabel('Effective capacity retention (S4)'); ax.set_ylabel('Integrated fit score (S1–S4)')
    ax.set_title('Integrated envelope: fit by candidate/profile (conceptual)'); ax.legend(); ax.grid(alpha=0.2)
    fig.tight_layout(); fig.savefig(os.path.join(FIG,'architecture_operating_envelope.png'),dpi=150); plt.close(fig)
except Exception as e:
    print('figure_warning',e)

print(json.dumps({'rows':len(rows),'out':'outputs/architecture_operating_envelope.*'}))
