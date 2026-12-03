#!/usr/bin/env python3
import sys, re, os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

RAW = sys.argv[1]
VID = sys.argv[2] if len(sys.argv) > 2 else "?"
OUT = "/foss/designs/strong_arm/plots"
os.makedirs(OUT, exist_ok=True)
plt.rcParams.update({"font.size": 10, "axes.grid": True, "grid.alpha": 0.3,
                     "axes.spines.top": False, "axes.spines.right": False})

def read_raw(fn):
    txt = open(fn).read()
    head, vals = txt.split("Values:", 1)
    nvar = int(re.search(r"No\. Variables:\s*(\d+)", head).group(1))
    sec = head.split("\nVariables:", 1)[1]
    names = []
    for l in sec.strip().splitlines():
        p = l.split()
        if len(p) >= 2:
            names.append(re.sub(r"^v\((.*)\)$", r"\1", p[1].lower()))
    tok = np.array(vals.split(), dtype=float)
    npts = len(tok) // (nvar + 1)
    arr = tok[:npts * (nvar + 1)].reshape(npts, nvar + 1)[:, 1:]
    return {n: arr[:, i] for i, n in enumerate(names)}

D = read_raw(RAW)
t = D["time"] * 1e9  # ns

def get(n):
    n = n.lower()
    if n in D: return D[n]
    for k in D:
        if k.endswith("." + n): return D[k]
    raise KeyError(n)

PANELS = [
    ("CLK (V)",          [("clk", "CLK", "#7f7f7f")]),
    ("Core (V)",         [("vop", "VOP", "#1f77b4"), ("von", "VON", "#d62728")]),
    ("Inverter (V)",     [("vopb", "VOPB", "#1f77b4"), ("vonb", "VONB", "#d62728")]),
    ("Buffer kuat (V)",  [("vop_buf", "VOP_BUF", "#1f77b4"), ("von_buf", "VON_BUF", "#d62728")]),
    ("SR latch (V)",     [("q", "Q", "#1f77b4"), ("qb", "QB", "#d62728")]),
]

def draw(fname, xlim=None):
    fig, axs = plt.subplots(len(PANELS), 1, figsize=(9, 10), sharex=True)
    for ax, (ylab, sigs) in zip(axs, PANELS):
        for key, lab, col in sigs:
            try:
                ax.plot(t, get(key), color=col, lw=1.6, label=lab)
            except KeyError:
                print(f"peringatan: node '{key}' tidak ditemukan, dilewati")
        ax.axhline(0.9, color="k", lw=0.6, ls="--")
        ax.set_ylabel(ylab)
        ax.legend(loc="upper right", fontsize=8, ncol=2)
    axs[-1].set_xlabel("Waktu (ns)")
    if xlim: axs[-1].set_xlim(*xlim)
    axs[0].set_title(f"StrongARM latch: transien, VIP-VIN = {VID} mV")
    fig.tight_layout(); fig.savefig(f"{OUT}/{fname}", dpi=200); plt.close(fig)
    print("disimpan:", f"{OUT}/{fname}")

zoom = tuple(float(x) for x in os.environ.get("ZOOM", "0.9 2.2").split())
draw("tran_overview.png")
draw("tran_zoom.png", zoom)

# ---------- delay: crossing 0.9 V pertama setelah CLK naik ----------
def cross(x, y, level=0.9, after=0.0):
    for i in range(1, len(y)):
        if x[i] < after: continue
        a, b = y[i - 1] - level, y[i] - level
        if a == 0 or a * b < 0:
            f = 0 if b == a else -a / (b - a)
            return x[i - 1] + f * (x[i] - x[i - 1])
    return None

tclk = cross(t, get("clk"))
print(f"\nCLK naik melewati 0.9 V di {tclk:.3f} ns" if tclk else "\nCLK tidak ditemukan")
if tclk:
    for key in ["vop", "von", "vopb", "vonb", "vop_buf", "von_buf", "q", "qb"]:
        try:
            tc = cross(t, get(key), after=tclk)
        except KeyError:
            continue
        print(f"  clk -> {key:8s}: " + (f"{(tc - tclk) * 1e3:6.0f} ps" if tc else "tidak ada crossing"))
q, qb = get("q")[-1], get("qb")[-1]
print(f"\nKeputusan akhir: Q={q:.2f} V, QB={qb:.2f} V  (input {VID} mV)")
