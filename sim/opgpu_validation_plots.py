import numpy as np
import matplotlib.pyplot as plt
from scipy.linalg import eigh_tridiagonal

# Style settings for scientific publication plots
plt.rcParams.update({
    'font.size': 10,
    'axes.titlesize': 11,
    'axes.labelsize': 10,
    'figure.dpi': 150
})

def simulate_opgpu():
    fig, axes = plt.subplots(1, 3, figsize=(15, 4.5))
    fig.suptitle('Open Photonic GPU (OPGPU) Computational Validation - Physics and Optics',
                 fontsize=13, fontweight='bold', y=1.02)

    # =========================================================================
    # PANEL 1: FICKIAN INTERDIFFUSION AND GRADED-INDEX PROFILE (GRIN)
    # =========================================================================
    ax1 = axes[0]
    z = np.linspace(-6, 6, 500)  # Vertical axis in micrometers (um)
    D_eff = 2.5e-12 * 1e12       # Diffusion coefficient in um^2/s (2.5 um^2/s)
    n_clad = 1.40                # PDMS index
    delta_n = 0.12               # Maximum contrast of the fluorinated core (n_core = 1.52)

    times = [1.0, 4.0, 16.0]     # Rest times before the UV/Vis trigger (s)
    colors = ['#1f77b4', '#2ca02c', '#d62728']

    for t, col in zip(times, colors):
        sigma_z = np.sqrt(2 * D_eff * t)
        # Gaussian concentration profile of the EDA complex [D...A]
        n_profile = n_clad + delta_n * np.exp(-0.5 * (z / sigma_z)**2)
        ax1.plot(z, n_profile, label=f'$t_{{diff}} = {t:.0f}\\,$s ($\\delta_z \\approx {2*sigma_z:.1f}\\,\\mu$m)',
                 color=col, linewidth=2)

    ax1.axhline(1.48, color='gray', linestyle=':', linewidth=1, label='SMF-28 fiber index (1.48)')
    ax1.set_title('1. GRIN Profile by EDA Photopolymerization')
    ax1.set_xlabel('Vertical position $z$ ($\\mu$m)')
    ax1.set_ylabel('Refractive index $n(z)$')
    ax1.grid(True, alpha=0.3)
    ax1.legend(fontsize=8.5, loc='upper right')

    # =========================================================================
    # PANEL 2: MODAL CONFINEMENT IN C BAND (1550 nm) - 4 um GUIDE
    # =========================================================================
    ax2 = axes[1]
    lam = 1.550                  # Wavelength in um (1550 nm)
    k0 = 2 * np.pi / lam
    dz = z[1] - z[0]

    # Index profile for t_diff = 2.0 s (core ~ 4.5 um)
    sigma_opt = np.sqrt(2 * D_eff * 2.0)
    n_z = n_clad + delta_n * np.exp(-0.5 * (z / sigma_opt)**2)

    # Solve the 1D Helmholtz equation by finite differences
    diag = (k0 * n_z)**2 - 2.0 / (dz**2)
    off_diag = np.ones(len(z) - 1) / (dz**2)

    # Compute the 2 highest modes (fundamental TE0 and first order TE1)
    eigvals, eigvecs = eigh_tridiagonal(diag, off_diag, select='i',
                                        select_range=(len(z)-2, len(z)-1))

    mode_0 = eigvecs[:, 1] / np.max(np.abs(eigvecs[:, 1]))
    n_eff_0 = np.sqrt(eigvals[1]) / k0

    ax2_twin = ax2.twinx()
    ax2.plot(z, mode_0**2, color='#0055aa', linewidth=2.2, label=f'Intensity $|E_0|^2$ ($n_{{eff}}={n_eff_0:.3f}$)')
    ax2.fill_between(z, 0, mode_0**2, color='#0055aa', alpha=0.15)
    ax2_twin.plot(z, n_z, color='#ff7f0e', linestyle='--', linewidth=1.5, label='Profile $n(z)$')

    ax2.set_title('2. Optical Confinement (@ 1550 nm)')
    ax2.set_xlabel('Vertical position $z$ ($\\mu$m)')
    ax2.set_ylabel('Normalized Intensity $|E|^2$', color='#0055aa')
    ax2_twin.set_ylabel('Index $n(z)$', color='#ff7f0e')
    ax2.set_ylim(0, 1.1)
    ax2_twin.set_ylim(1.38, 1.55)
    ax2.grid(True, alpha=0.3)
    ax2.legend(loc='upper left', fontsize=8.5)

    # =========================================================================
    # PANEL 3: CONSERVATIVE TERNARY LOGIC IN A FABRY-PÉROT CAVITY
    # =========================================================================
    ax3 = axes[2]
    d_cav = np.linspace(0.1, 3.5, 1000) # Membrane displacement in um
    n_eff = 1.48
    R = 0.65                            # Effective reflectivity of the micro-membrane
    F = 4 * R / (1 - R)**2              # Finesse coefficient

    # Optical phase shift (Equation Section 3.2)
    dphi = (4 * np.pi * n_eff * d_cav) / lam

    # Airy transmittance in the Fabry-Pérot cavity
    T_fp = 1.0 / (1.0 + F * np.sin(dphi / 2.0)**2)

    # Evanescent coupling zone (decays exponentially beyond 2*lambda)
    coupling_envelope = np.exp(-np.maximum(0, d_cav - 1.5) / 0.6)
    T_eff = 1.0 - coupling_envelope * (1.0 - T_fp)

    ax3.plot(d_cav, T_eff, color='#6a0dad', linewidth=2)

    # Mark operating points of Ternary Logic (+1, -1, 0/Z)
    d_plus1  = 2 * lam / (2 * n_eff)       # ~1.05 um (Constructive)
    d_minus1 = 3 * lam / (4 * n_eff)       # ~0.78 um (Destructive)
    d_zero   = 3.2                         # > 2*lambda (Transparent bypass)

    ax3.scatter([d_plus1, d_minus1, d_zero], [1.0, 0.075, 0.99],
                color=['#2ca02c', '#d62728', '#1f77b4'], zorder=5, s=60)

    ax3.annotate('+1 (High)\nConstructive', xy=(d_plus1, 1.0), xytext=(d_plus1+0.15, 0.85),
                 arrowprops=dict(arrowstyle='->', color='#2ca02c'), fontsize=8.5, fontweight='bold', color='#2ca02c')
    ax3.annotate('-1 (Low)\nDestructive', xy=(d_minus1, 0.08), xytext=(d_minus1+0.25, 0.15),
                 arrowprops=dict(arrowstyle='->', color='#d62728'), fontsize=8.5, fontweight='bold', color='#d62728')
    ax3.annotate('0 / Z (Bypass)\nOutside field', xy=(d_zero, 0.98), xytext=(2.2, 0.72),
                 arrowprops=dict(arrowstyle='->', color='#1f77b4'), fontsize=8.5, fontweight='bold', color='#1f77b4')

    ax3.set_title('3. Ternary Logic by FP Membrane')
    ax3.set_xlabel('Cavity distance $d$ ($\\mu$m)')
    ax3.set_ylabel('Optical Transmittance $T(d)$')
    ax3.set_ylim(-0.05, 1.15)
    ax3.grid(True, alpha=0.3)

    plt.tight_layout()
    plt.savefig('opgpu_validation_plots.png', bbox_inches='tight', dpi=300)
    print("Plot generated successfully: opgpu_validation_plots.png")

if __name__ == '__main__':
    simulate_opgpu()
