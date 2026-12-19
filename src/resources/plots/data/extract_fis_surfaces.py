#!/usr/bin/env python3
"""Ekstrak grid permukaan kendali FIS dari model notebook final.

Sumber logika identik dengan ecooffice_fuzzy_analysis.ipynb (sel 5, 7, 8, 9,
38, dan 52): Mamdani MIN-MAX-centroid untuk modul termal serta klasifikasi
berbasis aturan untuk modul energi. Keluaran:
  - termal_surface.csv: T (C), RH (%), Z (skor kenyamanan 0-10)
  - energi_surface.csv: P (W), PF, status, Z (indeks 0-3)
Skrip hanya membutuhkan numpy.
"""
from pathlib import Path

import numpy as np

OUT_DIR = Path(__file__).resolve().parent

# ---------- Modul termal (identik sel 5, 7, 8 notebook) ----------
TEMP_MF = {
    "COLD": ("trap", 20.0, 20.0, 23.0, 24.5),
    "COOL": ("trim", 23.0, 24.5, 26.0),
    "COMFORTABLE": ("trim", 24.0, 26.5, 29.0),
    "WARM": ("trim", 26.0, 28.0, 30.0),
    "HOT": ("trap", 28.0, 29.5, 35.0, 35.0),
}
RH_MF = {
    "DRY": ("trim", 30.0, 40.0, 50.0),
    "COMFORTABLE": ("trim", 45.0, 60.0, 75.0),
    "HUMID": ("trim", 70.0, 80.0, 90.0),
}
OUT_MF = {
    "COLD": (0.0, 2.0, 4.0),
    "COOL": (2.0, 3.5, 5.0),
    "COMFORTABLE": (4.0, 5.5, 7.0),
    "WARM": (5.5, 7.0, 8.5),
    "HOT": (7.0, 8.5, 10.0),
}
THERMAL_RULES = [
    ("COLD", None, "COLD"),
    ("COOL", None, "COOL"),
    ("COMFORTABLE", "COMFORTABLE", "COMFORTABLE"),
    ("COMFORTABLE", "DRY", "COOL"),
    ("COMFORTABLE", "HUMID", "WARM"),
    ("WARM", None, "WARM"),
    ("HOT", None, "HOT"),
    ("COLD", "HUMID", "COOL"),
]
Z_GRID = np.linspace(0, 10, 101)


def trapmf(x, a, b, c, d):
    x = np.asarray(x, dtype=float)
    up = np.clip((x - a) / (b - a), 0.0, 1.0) if b > a else (x >= a).astype(float)
    down = np.clip((d - x) / (d - c), 0.0, 1.0) if d > c else (x <= d).astype(float)
    return np.minimum(up, down)


def trimf(x, a, b, c):
    x = np.asarray(x, dtype=float)
    left = np.clip((x - a) / (b - a), 0.0, 1.0) if b > a else (x >= b).astype(float)
    right = np.clip((c - x) / (c - b), 0.0, 1.0) if c > b else (x <= b).astype(float)
    return np.minimum(left, right)


def mf_values(kind, x, params):
    return trapmf(x, *params) if kind == "trap" else trimf(x, *params)


def mf_scalar(mfs, x):
    return {k: float(mf_values(kind, x, params)) for k, (kind, *params) in mfs.items()}


def mamdani_thermal(t, h):
    T = mf_scalar(TEMP_MF, t)
    H = mf_scalar(RH_MF, h)
    agg = {k: 0.0 for k in OUT_MF}
    for temp_label, hum_label, out_label in THERMAL_RULES:
        strength = T.get(temp_label, 0.0)
        if hum_label:
            strength = min(strength, H.get(hum_label, 0.0))
        agg[out_label] = max(agg[out_label], strength)
    num = den = 0.0
    for z in Z_GRID:
        mu = 0.0
        for label, strength in agg.items():
            if strength > 0:
                a, b, c = OUT_MF[label]
                mu = max(mu, min(strength, float(trimf(z, a, b, c))))
        num += z * mu
        den += mu
    return num / den if den else 0.0


# ---------- Modul energi (identik sel 5, 9, 52 notebook) ----------
POWER_STANDBY, POWER_ECON, POWER_NORMAL, POWER_FULL = 0.5, 25.0, 65.0, 99.0
LOAD_GATE, PF_BAD = 25.0, 0.85
ENERGY_GROUPS = {
    "EKONOMIS": ["R1", "R2", "R3", "R4"],
    "NORMAL": ["R5", "R6", "R7", "R8", "R9"],
    "BOROS": ["R10", "R11", "R12", "R13", "R14", "R15"],
}
STATUS_INDEX = {"STANDBY": 0, "EKONOMIS": 1, "NORMAL": 2, "BOROS": 3}


def power_mfs(p):
    p = np.asarray(p, dtype=float)
    return {
        "STANDBY": trapmf(p, 0.0, 0.0, 0.3, 0.5),
        "EKONOMIS": trimf(p, 0.5, 15.0, 25.0),
        "NORMAL": trimf(p, 25.0, 45.0, 65.0),
        "BOROS": trapmf(p, 65.0, 99.0, 150.0, 150.0),
    }


def pf_mfs(pf):
    pf = np.asarray(pf, dtype=float)
    return {
        "BURUK": trapmf(pf, 0.0, 0.0, 0.5, 0.6),
        "CUKUP": trimf(pf, 0.55, 0.70, 0.85),
        "BAIK": trapmf(pf, 0.8, 0.9, 1.0, 1.0),
    }


def q_mfs(power, pf, q=None):
    if q is None or not np.isfinite(q):
        q = abs(float(power)) * np.sqrt(max(0.0, 1 - float(pf) ** 2))
    return {
        "RENDAH": trapmf(q, 0.0, 0.0, 15.0, 25.0),
        "SEDANG": trimf(q, 20.0, 37.5, 55.0),
        "TINGGI": float(trapmf(q, 45.0, 60.0, 150.0, 150.0)),
    }


def classify_energy(power, voltage, pf, q=None):
    p = float(power) if np.isfinite(power) else np.nan
    if not np.isfinite(p) or p <= POWER_STANDBY:
        return "STANDBY"
    if p >= POWER_FULL or p >= POWER_NORMAL:
        return "BOROS"
    if float(pf) < PF_BAD and p >= LOAD_GATE and float(voltage) > 0:
        return "BOROS"
    P, F = power_mfs(power), pf_mfs(pf)
    Q = q_mfs(power, pf, q)
    v_ok = 1.0 if float(voltage) > 0 else 0.0
    v_bad = 1.0 if (float(voltage) > 0 and (float(voltage) < 200 or float(voltage) > 240)) else 0.0
    gate = 1.0 if (float(power) >= LOAD_GATE and float(voltage) > 0) else 0.0
    f = lambda x: float(np.asarray(x))
    s = {
        "R1": min(f(P["EKONOMIS"]), f(F["BAIK"])),
        "R2": min(f(P["EKONOMIS"]), f(Q["RENDAH"])),
        "R3": min(f(P["EKONOMIS"]), v_ok),
        "R4": min(f(F["BAIK"]), f(Q["RENDAH"])),
        "R5": min(f(P["NORMAL"]), f(F["CUKUP"])),
        "R6": min(f(P["NORMAL"]), v_ok),
        "R7": min(f(P["NORMAL"]), f(Q["SEDANG"])),
        "R8": min(f(F["CUKUP"]), v_ok),
        "R9": min(f(P["EKONOMIS"]), f(F["BURUK"])),
        "R10": f(P["BOROS"]),
        "R11": min(f(F["BURUK"]), gate),
        "R12": f(Q["TINGGI"]),
        "R13": v_bad,
        "R14": min(f(P["NORMAL"]), f(F["BURUK"]), gate),
        "R15": min(f(P["BOROS"]), f(Q["TINGGI"])),
    }
    agg = {g: max(s[r] for r in ids) for g, ids in ENERGY_GROUPS.items()}
    best = max(agg.values())
    if best <= 0:
        return "NORMAL"
    winners = [k for k, v in agg.items() if v >= best - 1e-9]
    return "NORMAL" if len(winners) > 1 else winners[0]


def main():
    # Grid termal: RH dibatasi 32,5-87,5% karena tepat di RH 30%/90% pada
    # sekitar suhu 26-26,5 C tidak ada aturan yang menyala (fallback skor 0).
    t_vals = np.linspace(20.0, 35.0, 31)
    h_vals = np.linspace(32.5, 87.5, 23)
    lines = ["T,RH,Z"]
    for t in t_vals:
        for h in h_vals:
            lines.append(f"{t:.4f},{h:.4f},{mamdani_thermal(t, h):.6f}")
    (OUT_DIR / "termal_surface.csv").write_text("\n".join(lines) + "\n", encoding="utf-8")

    # Grid energi pada tegangan nominal 220 V; titik ambang dimasukkan tepat
    # agar dinding keputusan terlihat tajam.
    p_base = list(np.linspace(0.0, 110.0, 39))
    p_vals = sorted(set(round(float(x), 4) for x in p_base + [POWER_STANDBY, POWER_ECON, POWER_NORMAL, POWER_FULL]))
    pf_base = list(np.linspace(0.30, 1.00, 22))
    pf_vals = sorted(set(round(float(x), 4) for x in pf_base + [PF_BAD]))
    lines = ["P,PF,Status,Z"]
    for p in p_vals:
        for pf in pf_vals:
            status = classify_energy(p, 220.0, pf)
            lines.append(f"{p:.4f},{pf:.4f},{status},{STATUS_INDEX[status]}")
    (OUT_DIR / "energi_surface.csv").write_text("\n".join(lines) + "\n", encoding="utf-8")

    print(f"termal_surface.csv: {len(t_vals)} x {len(h_vals)} titik")
    print(f"energi_surface.csv: {len(p_vals)} x {len(pf_vals)} titik")


if __name__ == "__main__":
    main()
