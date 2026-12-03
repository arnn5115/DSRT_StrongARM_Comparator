#!/usr/bin/env python3
import argparse, re, subprocess, os, sys, time
import numpy as np

SIM = "/headless/.xschem/simulations"
NET = f"{SIM}/tb_strong_arm.spice"
CSV = os.environ.get("CSV", "/foss/designs/strong_arm/rx_check_results.csv")

ap = argparse.ArgumentParser()
ap.add_argument("--amp", type=float, default=20, help="amplitudo input diferensial (mV)")
ap.add_argument("--bits", type=int, default=64)
ap.add_argument("--mm", type=int, default=0, help="1 = pakai mismatch (_mm)")
ap.add_argument("--seeds", default="1", help="daftar seed, dipakai jika --mm 1")
ap.add_argument("--tclk", default="1", help="periode clock (ns), boleh daftar: 1.25,1,0.9")
ap.add_argument("--vcm", type=float, default=0.9)
ap.add_argument("--opt", default="", help="opsi ngspice tambahan")
ap.add_argument("--pvt", default="tt,27,1.8;ss,85,1.62;ss,-40,1.62;ff,-40,1.98;ff,85,1.98;sf,27,1.8;fs,27,1.8",
                help="corner,suhu,vdd dipisah titik koma")
args = ap.parse_args()

def prbs7(n):
    s, out = 0x7F, []
    for _ in range(n):
        b = ((s >> 6) ^ (s >> 5)) & 1
        s = ((s << 1) | b) & 0x7F
        out.append(b)
    return out

def read_raw(fn):
    txt = open(fn).read()
    head, vals = txt.split("Values:", 1)
    nvar = int(re.search(r"No\. Variables:\s*(\d+)", head).group(1))
    sec = head.split("\nVariables:", 1)[1]
    names = []
    for l in sec.strip().splitlines():
        p = l.split()
        if len(p) >= 2:
            n = p[1].lower()
            n = re.sub(r"^v\((.*)\)$", r"\1", n)
            n = re.sub(r"^i\((.*)\)$", r"\1#branch", n)
            names.append(n)
    tok = np.array(vals.split(), dtype=float)
    npts = len(tok) // (nvar + 1)
    arr = tok[:npts * (nvar + 1)].reshape(npts, nvar + 1)[:, 1:]
    return {n: arr[:, i] for i, n in enumerate(names)}

def cross(t, y, lev, t0, t1, rising):
    for j in np.where((t >= t0) & (t <= t1))[0]:
        if j == 0: continue
        a, b = y[j - 1] - lev, y[j] - lev
        if (rising and a < 0 <= b) or ((not rising) and a > 0 >= b):
            f = 0 if b == a else -a / (b - a)
            return t[j - 1] + f * (t[j] - t[j - 1])
    return None

base = open(NET).read()
base = re.sub(r"(?ims)^[ \t]*\.control\b.*?^[ \t]*\.endc\b[^\n]*\n", "", base)
base = re.sub(r"(?im)^[ \t]*\.end[ \t]*\r?$\n?", "", base)

def pwl(bits, T, amp):
    a = amp * 1e-3
    lv = lambda b: a if b else -a
    pts = [(0.0, lv(bits[0]))]
    for k in range(1, len(bits)):
        tc = 1e-9 + (k - 1) * T + 0.75 * T
        pts += [(tc, lv(bits[k - 1])), (tc + 50e-12, lv(bits[k]))]
    items = [f"{t:.6e} {v:.6g}" for t, v in pts]
    lines = ["Vvid vid 0 PWL("]
    for i in range(0, len(items), 4):
        lines.append("+ " + " ".join(items[i:i + 4]))
    lines.append("+ )")
    return "\n".join(lines) + "\n"

def build(corner, temp, vdd, tclk, seed, bits, raw):
    s = base
    s = re.sub(r"(?i)(sky130\.lib\.spice\s+)\w+", rf"\g<1>{corner}{'_mm' if args.mm else ''}", s)
    s = re.sub(r"(?im)^\.temp\s+\S+", f".temp {temp}", s)
    for k, v in (("vdd", vdd), ("vcm", args.vcm), ("tclk", f"{tclk}n")):
        s = re.sub(rf"(?im)^(\.param[^\n]*?\b){k}=\S+", rf"\g<1>{k}={v}", s)
    s = re.sub(r"v\(qb\)=1\.8", f"v(qb)={vdd}", s)
    s = re.sub(r"(?im)^Vvid\b[^\n]*\n", "", s)
    s = re.sub(r"(?im)^(Vswen\s+swen\s+0\s+DC\s+)\S+", r"\g<1>0", s)
    T = tclk * 1e-9
    N = len(bits)
    tstop = 1e-9 + N * T + 0.05e-9
    s += "\n" + pwl(bits, T, args.amp)
    if args.opt:
        s += f".option {args.opt}\n"
    s += ".control\nset noaskquit\nset filetype=ascii\n"
    if args.mm:
        s += f"setseed {seed}\nmc_source\n"
    s += f"tran 2p {tstop:.6e}\nwrite {raw} v(q) v(qb) v(clk) v(vop) v(von) i(vsup)\nquit\n.endc\n.end\n"
    return s

def analyze(raw, tclk, vdd, bits):
    D = read_raw(raw)
    t = D["time"]
    if t[-1] < 0.98 * (1e-9 + len(bits) * tclk * 1e-9):
        return None
    def g(n):
        if n in D: return D[n]
        return next(D[k] for k in D if k.endswith("." + n))
    q, clk, vop, von, ii = g("q"), g("clk"), g("vop"), g("von"), g("vsup#branch")
    Tn = tclk * 1e-9; N = len(bits); mid = vdd / 2
    errs = 0; defs = []; dc = []; dd = []; nocross = 0; prev = None
    for k in range(N):
        tr = 1e-9 + k * Tn; ts = tr + 0.9 * Tn
        dec = 1 if np.interp(ts, t, q) > mid else 0
        errs += int(dec != bits[k])
        defs.append(vdd - min(np.interp(ts, t, vop), np.interp(ts, t, von)))
        tc = cross(t, clk, mid, tr - 0.1 * Tn, tr + 0.3 * Tn, True)
        if tc is None:
            nocross += 1; prev = dec; continue
        c = [cross(t, y, mid, tc, tr + 0.9 * Tn, False) for y in (vop, von)]
        c = [x for x in c if x is not None]
        if c: dc.append(min(c) - tc)
        else: nocross += 1
        if prev is not None and dec != prev:
            x = cross(t, q, mid, tc, tr + 0.9 * Tn, bool(dec))
            if x is not None: dd.append(x - tc)
        prev = dec
    m = (t >= 1e-9) & (t <= 1e-9 + N * Tn)
    trap = getattr(np, "trapezoid", None) or np.trapz
    E = trap(-ii[m] * vdd, t[m]) / N
    return dict(errs=errs, N=N, nocross=nocross, defmax=max(defs) * 1e3,
                dc_mean=np.mean(dc) * 1e12 if dc else float("nan"),
                dc_max=max(dc) * 1e12 if dc else float("nan"),
                dd_max=max(dd) * 1e12 if dd else float("nan"),
                E=E * 1e15)

bits = prbs7(args.bits)
pvts = [tuple(x.split(",")) for x in args.pvt.split(";")]
tclks = [float(x) for x in args.tclk.split(",")]
seeds = args.seeds.split(",") if args.mm else ["-"]
raw = f"{SIM}/rx_check.raw"
hdr = f"{'corner':6s} {'T':>4s} {'vdd':>5s} {'tclk':>5s} {'seed':>4s} | {'err':>7s} {'nocr':>4s} | {'core ps(avg/max)':>16s} {'dec max':>7s} | {'reset def mV':>12s} | {'E fJ/bit':>8s} | hasil"
print(f"amp={args.amp} mV, bits={args.bits}, mm={args.mm}, vcm={args.vcm}\n" + hdr)
rows = ["corner,temp,vdd,tclk_ns,seed,errors,bits,nocross,core_avg_ps,core_max_ps,dec_max_ps,reset_def_mV,E_fJ_per_bit,result"]
for (c, T, v) in pvts:
    for tclk in tclks:
        for sd in seeds:
            if os.path.exists(raw): os.remove(raw)
            sp = f"{SIM}/rx_check.spice"
            open(sp, "w").write(build(c, T, float(v), tclk, sd, bits, raw))
            r = subprocess.run(["ngspice", "-b", sp], capture_output=True, text=True, cwd=SIM)
            open(f"{SIM}/rx_check.log", "w").write(r.stdout + r.stderr)
            if not os.path.exists(raw) or os.path.getsize(raw) == 0:
                print(f"{c:6s} {T:>4s} {v:>5s} {tclk:>5g} {sd:>4s} | simulasi gagal, lihat {SIM}/rx_check.log")
                rows.append(f"{c},{T},{v},{tclk},{sd},,,,,,,,,GAGAL"); continue
            a = analyze(raw, tclk, float(v), bits)
            if a is None:
                print(f"{c:6s} {T:>4s} {v:>5s} {tclk:>5g} {sd:>4s} | SIMULASI BERHENTI sebelum selesai (konvergensi), bukan hasil rangkaian")
                rows.append(f"{c},{T},{v},{tclk},{sd},,,,,,,,,BERHENTI")
                continue
            ok = a["errs"] == 0 and a["nocross"] == 0 and a["defmax"] < 50
            res = "PASS" if ok else "FAIL"
            print(f"{c:6s} {T:>4s} {v:>5s} {tclk:>5g} {sd:>4s} | {a['errs']:>3d}/{a['N']:<3d} {a['nocross']:>4d} | "
                  f"{a['dc_mean']:>7.0f}/{a['dc_max']:<7.0f} {a['dd_max']:>7.0f} | {a['defmax']:>12.1f} | {a['E']:>8.0f} | {res}")
            rows.append(f"{c},{T},{v},{tclk},{sd},{a['errs']},{a['N']},{a['nocross']},{a['dc_mean']:.0f},{a['dc_max']:.0f},{a['dd_max']:.0f},{a['defmax']:.1f},{a['E']:.0f},{res}")
open(CSV, "w").write("\n".join(rows) + "\n")
print(f"\nhasil disimpan di {CSV}")
