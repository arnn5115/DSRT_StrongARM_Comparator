import re, os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

SIM = "/headless/.xschem/simulations"
OUT = "/foss/designs/strong_arm/plots"
VRANGE = 0.030
os.makedirs(OUT, exist_ok=True)
plt.rcParams.update({"font.size": 11, "axes.grid": True, "grid.alpha": 0.3,
                     "axes.spines.top": False, "axes.spines.right": False})
C1, C2, C3 = "#1f77b4", "#d62728", "#2ca02c"

def num(s):
    try: return float(s)
    except ValueError: return None

# ---------- Monte Carlo ----------
pairs, u = [], None
for line in open(f"{SIM}/mc_log.txt"):
    p = line.split()
    if len(p) != 2: continue
    v = num(p[1])
    if p[0] == "UP": u = v
    elif p[0] == "DN":
        if (u is not None and v is not None and u != 0 and v != 0
                and abs(u) < VRANGE and abs(v) < VRANGE):
            pairs.append((u, v))
        u = None
P = np.array(pairs)
up, dn = P[:, 0] * 1e3, P[:, 1] * 1e3          # mV
vos, hyst = (up + dn) / 2, up - dn
n = len(vos)
mu, sd = vos.mean(), vos.std(ddof=1)
se = sd / np.sqrt(2 * (n - 1))

# ---------- Delay ----------
vid, tdq, tdqb = [], [], []
for line in open(f"{SIM}/delay.txt"):
    a = re.search(r"vid=([0-9.eE+-]+)", line)
    b = re.search(r"tdq=([0-9.eE+-]+)", line)
    c = re.search(r"tdqb=([0-9.eE+-]+)", line)
    if a and b and c:
        vid.append(float(a.group(1)) * 1e3)
        tdq.append(float(b.group(1)) * 1e12)
        tdqb.append(float(c.group(1)) * 1e12)

# ---------- Energy ----------
energy = None
m = re.search(r"=\s*([0-9.eE+-]+)\s*J", open(f"{SIM}/energy.txt").read())
if m: energy = float(m.group(1)) * 1e15        # fJ

# ---------- panel drawers ----------
def draw_hist(ax):
    bw = 4.0
    bins = np.arange(np.floor(vos.min() / bw) * bw, vos.max() + bw, bw)
    ax.hist(vos, bins=bins, color=C1, alpha=0.75, edgecolor="white")
    x = np.linspace(mu - 4 * sd, mu + 4 * sd, 300)
    ax.plot(x, n * bw * np.exp(-(x - mu) ** 2 / (2 * sd ** 2)) / (sd * np.sqrt(2 * np.pi)),
            color=C2, lw=2, label=f"Fit Gauss: $\\mu$={mu:.2f} mV, $\\sigma$={sd:.1f} mV")
    ax.axvline(0, color="k", lw=0.8, ls="--")
    ax.set_xlabel("Offset input-referred (mV)")
    ax.set_ylabel("Jumlah sampel")
    ax.set_title(f"Distribusi offset (Monte Carlo, n={n})")
    ax.legend(loc="upper right", fontsize=9)

def draw_hyst(ax):
    lim = max(abs(up).max(), abs(dn).max()) * 1.1
    ax.plot([-lim, lim], [-lim, lim], "k--", lw=1, label="UP = DN")
    ax.scatter(up, dn, color=C3, s=30, alpha=0.8)
    ax.set_xlabel("Offset sweep naik (mV)")
    ax.set_ylabel("Offset sweep turun (mV)")
    ax.set_title(f"Naik vs turun (selisih rata-rata {hyst.mean():.2f} mV)")
    ax.set_aspect("equal"); ax.legend(fontsize=9)

def draw_delay(ax):
    ax.plot(vid, tdq, "o-", color=C1, lw=2, label="clk$\\to$Q naik")
    ax.plot(vid, tdqb, "s-", color=C2, lw=2, label="clk$\\to$QB turun")
    ax.set_xscale("log")
    ax.set_xticks(vid); ax.set_xticklabels([f"{v:g}" for v in vid])
    ax.minorticks_off()
    ax.set_xlabel("Overdrive input (mV)")
    ax.set_ylabel("Delay (ps)")
    ax.set_title("Delay vs overdrive")
    ax.legend(fontsize=9)

def draw_text(ax):
    ax.axis("off")
    rows = [("Proses / corner", "sky130, tt_mm, 27 °C"),
            ("VDD / clock", "1.8 V / 1 GHz"),
            ("Beban output", "5 fF per sisi"),
            ("Sigma offset", f"{sd:.1f} mV (±{se:.1f}, n={n})"),
            ("Mean offset", f"{mu:.2f} mV")]
    if tdq: rows.append(("Delay clk→Q",
                         f"{tdq[0]:.0f} ps ({vid[0]:.0f} mV)"))
    if energy: rows.append(("Energi per siklus", f"{energy:.0f} fJ"))
    t = ax.table(cellText=rows, colLabels=["Parameter", "Hasil"], loc="center",
                 cellLoc="left", colWidths=[0.55, 0.45])
    t.auto_set_font_size(False); t.set_fontsize(10); t.scale(1, 1.8)
    for (r, c), cell in t.get_celld().items():
        if r == 0: cell.set_facecolor("#dbe9f6"); cell.set_text_props(weight="bold")
    ax.set_title("Ringkasan")

def save(fn, drawer, size=(6.5, 4.5)):
    fig, ax = plt.subplots(figsize=size)
    drawer(ax); fig.tight_layout()
    fig.savefig(f"{OUT}/{fn}", dpi=200); plt.close(fig)

save("1_offset_hist.png", draw_hist)
save("2_naik_vs_turun.png", draw_hyst, (5.5, 5.5))
save("3_delay_vs_overdrive.png", draw_delay)

# ---------- waveform sample ----------
d = np.loadtxt(f"{SIM}/run_mc.txt")
t, vd, q = d[:, 0] * 1e9, (d[:, 1] - d[:, 3]) * 1e3, d[:, 5]
fig, (a1, a2) = plt.subplots(2, 1, figsize=(8, 5.5), sharex=True,
                             gridspec_kw={"height_ratios": [1, 1]})
a1.plot(t, vd, color=C1, lw=1.5)
a1.axhline(0, color="k", lw=0.8, ls="--")
a1.set_ylabel("V(VIP) - V(VIN) (mV)")
a1.set_title("Sweep input dan keputusan latch (satu sampel Monte Carlo)")
a2.plot(t, q, color=C2, lw=0.8)
a2.set_ylabel("V(Q) (V)"); a2.set_xlabel("Waktu (ns)")
fig.tight_layout(); fig.savefig(f"{OUT}/4_waveform_sweep.png", dpi=200); plt.close(fig)

# ---------- ringkasan 2x2 untuk slide ----------
fig, ax = plt.subplots(2, 2, figsize=(12, 9))
draw_hist(ax[0, 0]); draw_delay(ax[0, 1]); draw_hyst(ax[1, 0]); draw_text(ax[1, 1])
fig.suptitle("StrongARM latch, sky130: ringkasan simulasi", fontsize=14, weight="bold")
fig.tight_layout(); fig.savefig(f"{OUT}/5_ringkasan.png", dpi=200); plt.close(fig)

print(f"n={n}  sigma={sd:.2f} mV  mean={mu:.2f} mV  -> gambar di {OUT}")
