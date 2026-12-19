import json, sys, numpy as np, pandas as pd
from pathlib import Path

# Usage: python extract_pgfplots.py [sheet.xlsx]
# Default input is the snapshot used for the corrected notebook:
#   sha256 a7ca6b83ebb2fa96acc4b943e98682eb23a6c6d8445fdf70f39e02528ba18aba
SHEET = sys.argv[1] if len(sys.argv) > 1 else "/private/tmp/phase4-sheet.xlsx"
OUT = Path(__file__).resolve().parent
OUT.mkdir(parents=True, exist_ok=True)
START, END = "2025-10-03", "2026-03-09"
CAL_TEMP_SLOPE, CAL_TEMP_INTERCEPT = 0.923, -1.618
CAL_RH_SLOPE, CAL_RH_INTERCEPT = 0.926, 18.052
POWER_STANDBY, POWER_ECON, POWER_NORMAL, POWER_FULL = 0.5, 25.0, 65.0, 99.0
LOAD_GATE, PF_BAD = 25.0, 0.85

raw = pd.read_excel(SHEET, sheet_name=None, header=None)
def sheet_to_frame(raw_frame):
    for i in range(min(8, len(raw_frame))):
        vals = [str(v).strip().lower() for v in raw_frame.iloc[i].tolist()]
        if any("timestamp" in v for v in vals):
            header = [str(v).strip() for v in raw_frame.iloc[i].tolist()]
            df = raw_frame.iloc[i+1:].copy()
            df.columns = header
            df = df.loc[:, ~pd.Index(df.columns).str.startswith("Unnamed")]
            return df.reset_index(drop=True)
    return raw_frame.copy()
main = sheet_to_frame(raw["Main"]); pre = sheet_to_frame(raw["Pre-Calibration Data"]); post = sheet_to_frame(raw["Post-Calibration Data"])
def find_col(df, *names):
    cols = list(df.columns)
    for n in names:
        for c in cols:
            if str(c).strip().lower() == n.lower(): return c
    for n in names:
        for c in cols:
            if n.lower() in str(c).lower(): return c
    raise KeyError((names, cols))
def parse_time(s):
    out = pd.to_datetime(s, errors="coerce")
    valid = out.dropna()
    if len(valid)==0 or valid.dt.year.min()<2000 or valid.dt.year.max()>2100:
        num = pd.to_numeric(s, errors="coerce")
        out = pd.to_datetime(num, unit="D", origin="1899-12-30", errors="coerce")
    return out
C_VOLT=find_col(main,"AC Voltage (V0)","AC Voltage","V0"); C_POW=find_col(main,"AC Power (V2)","AC Power","V2"); C_PF=find_col(main,"Cos Phi (V3)","Cos Phi","PF")
C_TEMP=find_col(main,"Temperatur (V8)","Temperature (V8)","Temperatur"); C_HUM=find_col(main,"Humidity (V9)","Humidity")
main["Timestamp"]=parse_time(main[find_col(main,"Timestamp","Timestamp_DHT11")])
for c in [C_VOLT,C_POW,C_PF,C_TEMP,C_HUM]: main[c]=pd.to_numeric(main[c], errors="coerce")
main=main.dropna(subset=["Timestamp"]).sort_values("Timestamp").reset_index(drop=True)
mask=(main["Timestamp"]>=START)&(main["Timestamp"]<pd.Timestamp(END)+pd.Timedelta(days=1))
window=main.loc[mask].copy().reset_index(drop=True)
print("window rows", len(window))

# ---- calibration pairs ----
def cal_pair(df):
    td=find_col(df,"Temperatur DHT11 (°C)","Temperature_DHT11","Temperatur DHT11"); th=find_col(df,"Temperatur HTC-1 (°C)","Temperature_HTC1","Temperatur HTC1")
    hd=find_col(df,"Humidity DHT11 (%)","Humidity_DHT11","Humidity DHT11"); hh=find_col(df,"Humidity HTC-1 (%)","Humidity_HTC1","Humidity HTC1")
    out=df[[td,th,hd,hh]].copy(); out.columns=["t_dht","t_ref","h_dht","h_ref"]
    return out.apply(pd.to_numeric,errors="coerce").dropna()
pre_p, post_p = cal_pair(pre), cal_pair(post)
print("pairs", len(pre_p), len(post_p))
def calibration_metrics(a,b):
    a,b=np.asarray(a,float),np.asarray(b,float); d=a-b
    return {"n":int(len(a)),"bias":float(d.mean()),"mae":float(np.abs(d).mean()),"rmse":float(np.sqrt((d**2).mean())),"r2":float(np.corrcoef(a,b)[0,1]**2),"correl":float(np.corrcoef(a,b)[0,1])}
metrics=[]
for period, frame in [("Pra",pre_p),("Pasca",post_p)]:
    for var,key,unit in [("Suhu","t","C"),("RH","h","%")]:
        m=calibration_metrics(frame[f"{key}_dht"],frame[f"{key}_ref"])
        metrics.append({"periode":period,"variabel":var,"unit":unit,"n":m["n"],"mae":m["mae"],"r2":m["r2"],"bias":m["bias"],"abs_bias":abs(m["bias"]),"correl":m["correl"]})
pd.DataFrame(metrics).to_csv(OUT/"kalibrasi_metrik.csv", index=False, float_format="%.10g")
print(pd.DataFrame(metrics).to_string())

# ---- thermal fuzzy ----
TEMP_MF={"COLD":("trap",20.0,20.0,23.0,24.5),"COOL":("trim",23.0,24.5,26.0),"COMFORTABLE":("trim",24.0,26.5,29.0),"WARM":("trim",26.0,28.0,30.0),"HOT":("trap",28.0,29.5,35.0,35.0)}
RH_MF={"DRY":("trim",30.0,40.0,50.0),"COMFORTABLE":("trim",45.0,60.0,75.0),"HUMID":("trim",70.0,80.0,90.0)}
OUT_MF={"COLD":(0.0,2.0,4.0),"COOL":(2.0,3.5,5.0),"COMFORTABLE":(4.0,5.5,7.0),"WARM":(5.5,7.0,8.5),"HOT":(7.0,8.5,10.0)}
THERMAL_RULES=[("COLD",None,"COLD"),("COOL",None,"COOL"),("COMFORTABLE","COMFORTABLE","COMFORTABLE"),("COMFORTABLE","DRY","COOL"),("COMFORTABLE","HUMID","WARM"),("WARM",None,"WARM"),("HOT",None,"HOT"),("COLD","HUMID","COOL")]
Z_GRID=np.linspace(0,10,101)
CLASS_BOUNDS=[(2.5,"COLD"),(4.0,"COOL"),(6.0,"COMFORTABLE"),(7.5,"WARM")]
def trapmf(x,a,b,c,d):
    x=np.asarray(x,float)
    up=np.clip((x-a)/(b-a),0,1) if b>a else (x>=a).astype(float)
    down=np.clip((d-x)/(d-c),0,1) if d>c else (x<=d).astype(float)
    return np.minimum(up,down)
def trimf(x,a,b,c):
    x=np.asarray(x,float)
    left=np.clip((x-a)/(b-a),0,1) if b>a else (x>=a).astype(float)
    right=np.clip((c-x)/(c-b),0,1) if c>b else (x<=b).astype(float)
    return np.minimum(left,right)
def mf_values(kind,x,params): return trapmf(x,*params) if kind=="trap" else trimf(x,*params)
def mf_temp_scalar(t): return {k:float(mf_values(kind,t,params)) for k,(kind,*params) in TEMP_MF.items()}
def mf_rh_scalar(h): return {k:float(mf_values(kind,h,params)) for k,(kind,*params) in RH_MF.items()}
def mamdani_thermal(t,h):
    T,H=mf_temp_scalar(t),mf_rh_scalar(h); agg={k:0.0 for k in OUT_MF}
    for tl,hl,ol in THERMAL_RULES:
        s=T.get(tl,0.0)
        if hl: s=min(s,H.get(hl,0.0))
        agg[ol]=max(agg[ol],s)
    num=den=0.0
    for z in Z_GRID:
        mu=0.0
        for label,strength in agg.items():
            if strength>0:
                a,b,c=OUT_MF[label]; mu=max(mu,min(strength,float(trimf(z,a,b,c))))
        num+=z*mu; den+=mu
    return num/den if den else 0.0
def thermal_class(score):
    for bound,label in CLASS_BOUNDS:
        if score<=bound: return label
    return "HOT"
rows=[]
for t,h in zip(post_p["t_dht"].to_numpy(float), post_p["h_dht"].to_numpy(float)):
    sc=mamdani_thermal(t,h); rows.append({"t_cal":t,"h_cal":h,"score":sc,"kelas":thermal_class(sc)})
th=pd.DataFrame(rows)
th.to_csv(OUT/"termal_post_p.csv", index=False, float_format="%.6f")
print("post_p classes", th["kelas"].value_counts().to_dict())
coef=np.polyfit(th["t_cal"], th["score"],1)
print("trend score~t_cal", coef, "range t", th["t_cal"].min(), th["t_cal"].max(), "score range", th["score"].min(), th["score"].max())
val=[(23.5,73.8),(23.5,73.8),(23.9,72.8),(24.4,68.8),(24.4,70.8),(24.8,63.8),(25.2,63.8),(25.2,64.8),(26.7,46.8),(26.7,51.8),(27.2,56.9),(27.7,56.9),(27.7,56.0),(28.1,54.1),(28.1,56.0)]
vc={}
for t,h in val:
    k=thermal_class(mamdani_thermal(t,h)); vc[k]=vc.get(k,0)+1
print("VALIDATION_VECTORS direct classes", vc, [round(mamdani_thermal(t,h),4) for t,h in val])
print("post_p rows:\n", th.to_string())

# ---- energy ----
def power_mfs(p):
    p=np.asarray(p,float)
    return {"STANDBY":trapmf(p,0,0,0.3,0.5),"EKONOMIS":trimf(p,0.5,15,25),"NORMAL":trimf(p,25,45,65),"BOROS":trapmf(p,65,99,150,150)}
def pf_mfs(pf):
    pf=np.asarray(pf,float)
    return {"BURUK":trapmf(pf,0,0,0.5,0.6),"CUKUP":trimf(pf,0.55,0.70,0.85),"BAIK":trapmf(pf,0.8,0.9,1.0,1.0)}
def q_mfs(power,pf,q=None):
    if q is None or not np.isfinite(q): q=abs(float(power))*np.sqrt(max(0.0,1-float(pf)**2))
    return {"RENDAH":trapmf(q,0,0,15,25),"SEDANG":trimf(q,20,37.5,55),"TINGGI":float(trapmf(q,45,60,150,150))}
ENERGY_GROUPS={"EKONOMIS":["R1","R2","R3","R4"],"NORMAL":["R5","R6","R7","R8","R9"],"BOROS":["R10","R11","R12","R13","R14","R15"]}
def rule_strengths(power,voltage,pf,q=None):
    P,F=power_mfs(power),pf_mfs(pf); Q=q_mfs(power,pf,q)
    v_ok=1.0 if float(voltage)>0 else 0.0
    v_bad=1.0 if (float(voltage)>0 and (float(voltage)<200 or float(voltage)>240)) else 0.0
    gate=1.0 if (float(power)>=LOAD_GATE and float(voltage)>0) else 0.0
    f=lambda x: float(np.asarray(x))
    s={"R1":min(f(P["EKONOMIS"]),f(F["BAIK"])),"R2":min(f(P["EKONOMIS"]),f(Q["RENDAH"])),"R3":min(f(P["EKONOMIS"]),v_ok),"R4":min(f(F["BAIK"]),f(Q["RENDAH"])),
       "R5":min(f(P["NORMAL"]),f(F["CUKUP"])),"R6":min(f(P["NORMAL"]),v_ok),"R7":min(f(P["NORMAL"]),f(Q["SEDANG"])),"R8":min(f(F["CUKUP"]),v_ok),
       "R9":min(f(P["EKONOMIS"]),f(F["BURUK"])),"R10":f(P["BOROS"]),"R11":min(f(F["BURUK"]),gate),"R12":f(Q["TINGGI"]),"R13":v_bad,
       "R14":min(f(P["NORMAL"]),f(F["BURUK"]),gate),"R15":min(f(P["BOROS"]),f(Q["TINGGI"]))}
    return {g:max(s[r] for r in ids) for g,ids in ENERGY_GROUPS.items()}
def classify_energy(power,voltage,pf,q=None):
    p=float(power) if np.isfinite(power) else np.nan
    if not np.isfinite(p) or p<=POWER_STANDBY: return "STANDBY"
    if p>=POWER_FULL: return "BOROS"
    if p>=POWER_NORMAL: return "BOROS"
    if float(pf)<PF_BAD and p>=LOAD_GATE and float(voltage)>0: return "BOROS"
    agg=rule_strengths(p,voltage,pf,q); best=max(agg.values())
    if best<=0: return "NORMAL"
    winners=[k for k,v in agg.items() if v>=best-1e-9]
    return "NORMAL" if len(winners)>1 else winners[0]
energy_df=window[[C_POW,C_PF,C_VOLT]].copy()
for c in energy_df.columns: energy_df[c]=pd.to_numeric(energy_df[c],errors="coerce")
energy_df=energy_df.dropna(subset=[C_POW,C_PF,C_VOLT])
energy_df["Status"]=energy_df.apply(lambda r: classify_energy(r[C_POW],r[C_VOLT],r[C_PF]),axis=1)
status_dist=energy_df["Status"].value_counts().reindex(["STANDBY","EKONOMIS","NORMAL","BOROS"]).fillna(0).astype(int)
active_mask=(energy_df[C_POW]>5)&(energy_df[C_VOLT]>0)
energy_active=energy_df.loc[active_mask].copy()
active_dist=energy_active["Status"].value_counts().reindex(["STANDBY","EKONOMIS","NORMAL","BOROS"]).fillna(0).astype(int)
print("status all", status_dist.to_dict(), "active", len(energy_active), active_dist.to_dict())
print("active pct", (active_dist/len(energy_active)*100).round(2).to_dict())
# export scatter grouped status (compact CSV with status numeric/string)
sc=energy_active.rename(columns={C_POW:"P",C_PF:"PF",C_VOLT:"V"})[["P","PF","V","Status"]].copy()
sc["P"]=sc["P"].round(4); sc["PF"]=sc["PF"].round(6); sc["V"]=sc["V"].round(4)
sc.to_csv(OUT/"energi_aktif_scatter.csv", index=False)
print("active ranges P", sc["P"].min(), sc["P"].max(), "PF", sc["PF"].min(), sc["PF"].max())
print("episode >110W rows:", (sc["P"]>110).sum(), sc.loc[sc["P"]>110, ["P","PF","V","Status"]].to_string())
# box stats per status present
box_rows=[]
for st in ["EKONOMIS","NORMAL","BOROS"]:
    vals=energy_active.loc[energy_active["Status"]==st, C_POW].dropna().to_numpy(float)
    q1,med,q3=np.percentile(vals,[25,50,75])
    iqr=q3-q1; lo=q1-1.5*iqr; hi=q3+1.5*iqr
    inl=vals[(vals>=lo)&(vals<=hi)]; outl=np.sort(vals[(vals<lo)|(vals>hi)])
    box_rows.append({"status":st,"n":len(vals),"min":vals.min(),"q1":q1,"median":med,"q3":q3,"max":vals.max(),
                     "whisk_lo":inl.min(),"whisk_hi":inl.max(),"iqr_fence_lo":lo,"iqr_fence_hi":hi,
                     "n_outliers":len(outl),"outliers":",".join(f"{v:.3f}" for v in outl),"mean":vals.mean()})
bx=pd.DataFrame(box_rows)
bx.to_csv(OUT/"energi_aktif_boxplot.csv", index=False, float_format="%.6g")
print(bx.to_string())
print("active top 10 P:", np.sort(energy_active[C_POW].to_numpy())[-10:])

# ---- corrected main_jk (field) ----
main_rows = raw["Main"].values.tolist()
main_header_row = [str(v).strip() for v in main_rows[0]]
idx_temp = next(i for i,v in enumerate(main_header_row) if 'Temperatur (V8)' in v)
idx_hum = next(i for i,v in enumerate(main_header_row) if 'Humidity (V9)' in v)
main_jk = pd.DataFrame({
    'Timestamp': [r[0] for r in main_rows[1:]],
    'Temperature': pd.to_numeric([r[idx_temp] for r in main_rows[1:]], errors='coerce'),
    'Humidity': pd.to_numeric([r[idx_hum] for r in main_rows[1:]], errors='coerce'),
})
main_jk['Timestamp'] = parse_time(main_jk['Timestamp'])
main_jk = main_jk.dropna(subset=['Timestamp','Temperature','Humidity']).copy()
DEPLOY_CUT = pd.Timestamp('2025-10-04 13:10:33.857')
raw_early = main_jk['Timestamp'] < DEPLOY_CUT
print("main_jk rows", len(main_jk), "raw_early", int(raw_early.sum()))
main_jk.loc[raw_early, ['Temperature','Humidity']] = np.column_stack((
    CAL_TEMP_SLOPE*main_jk.loc[raw_early,'Temperature'].to_numpy(float)+CAL_TEMP_INTERCEPT,
    CAL_RH_SLOPE*main_jk.loc[raw_early,'Humidity'].to_numpy(float)+CAL_RH_INTERCEPT))
mask_jk=(main_jk['Timestamp']>=START)&(main_jk['Timestamp']<pd.Timestamp(END)+pd.Timedelta(days=1))
main_jk=main_jk.loc[mask_jk].copy().reset_index(drop=True)
print("main_jk in window", len(main_jk), "T range", main_jk["Temperature"].min(), main_jk["Temperature"].max(), "RH range", main_jk["Humidity"].min(), main_jk["Humidity"].max())
# hist counts
for col,name in [("Temperature","suhu"),("Humidity","rh")]:
    vals=main_jk[col].to_numpy(float)
    counts,edges=np.histogram(vals,bins=30)
    h=pd.DataFrame({"bin_lo":edges[:-1],"bin_hi":edges[1:],"count":counts})
    h.to_csv(OUT/f"pascakalibrasi_hist_{name}.csv", index=False, float_format="%.6f")
    print(name, "hist edges", edges[0], edges[-1], "max count", counts.max())
# scatter export: round 3 decimals
sct=pd.DataFrame({"T":main_jk["Temperature"].round(3),"RH":main_jk["Humidity"].round(3)})
sct.to_csv(OUT/"pascakalibrasi_scatter.csv", index=False)
print("scatter bytes", (OUT/"pascakalibrasi_scatter.csv").stat().st_size)
# box stats
br=[]
for col,name,unit in [("Temperature","Suhu","C"),("Humidity","RH","%")]:
    vals=main_jk[col].to_numpy(float)
    q1,med,q3=np.percentile(vals,[25,50,75]); iqr=q3-q1; lo=q1-1.5*iqr; hi=q3+1.5*iqr
    inl=vals[(vals>=lo)&(vals<=hi)]; outl=np.sort(vals[(vals<lo)|(vals>hi)])
    br.append({"variabel":name,"n":len(vals),"min":vals.min(),"q1":q1,"median":med,"q3":q3,"max":vals.max(),
               "whisk_lo":inl.min(),"whisk_hi":inl.max(),"n_outliers":len(outl),"outliers_min":outl.min() if len(outl) else np.nan,"outliers_max":outl.max() if len(outl) else np.nan,"mean":vals.mean()})
bdf=pd.DataFrame(br)
bdf.to_csv(OUT/"pascakalibrasi_boxplot.csv", index=False, float_format="%.6g")
print(bdf.to_string())

# summary JSON for report
summary={
 "window_rows":len(window),"post_p_n":len(post_p),"classes_post_p":th["kelas"].value_counts().to_dict(),
 "trend_coef":coef.tolist(),"active_n":len(energy_active),"active_dist":active_dist.to_dict(),
 "active_pct":(active_dist/len(energy_active)*100).round(2).to_dict(),
 "main_jk_n":len(main_jk),"raw_early":int(raw_early.sum()),
 "metrics":metrics,
}
print("SUMMARY", json.dumps(summary, default=str))

# ---- outlier coordinates for field boxplots ----
out_rows=[]
for col,name in [("Temperature","Suhu"),("Humidity","RH")]:
    vals=main_jk[col].to_numpy(float)
    q1,med,q3=np.percentile(vals,[25,50,75]); iqr=q3-q1; lo=q1-1.5*iqr; hi=q3+1.5*iqr
    for v in vals[(vals<lo)|(vals>hi)]:
        out_rows.append({"variabel":name,"nilai":round(float(v),3)})
pd.DataFrame(out_rows).to_csv(OUT/"pascakalibrasi_outliers.csv", index=False)
print("outliers exported", len(out_rows))
# thermal CSV with rug column
th["rug_y"]=0.02
th.to_csv(OUT/"termal_post_p.csv", index=False, float_format="%.6f")


# ---- turunan tambahan untuk figure PGFPlots ----
# 1) CSV per kelas termal (scatter panel d)
for cls, g in th.groupby("kelas"):
    g[["t_cal", "score"]].to_csv(OUT / f"termal_post_p_{cls.lower()}.csv", index=False, float_format="%.6f")
# 2) CSV aktif per status (scatter panel b Gambar 33)
for st in ["EKONOMIS", "NORMAL", "BOROS"]:
    g = sc[sc["Status"] == st]
    g[["P", "PF"]].to_csv(OUT / f"energi_aktif_{st.lower()}.csv", index=False, float_format="%.4f")
# 3) kolom center histogram + scatter plot subsample 1:4 (memori TikZ)
for name in ["suhu", "rh"]:
    h = pd.read_csv(OUT / f"pascakalibrasi_hist_{name}.csv")
    h["center"] = (h["bin_lo"] + h["bin_hi"]) / 2
    h.to_csv(OUT / f"pascakalibrasi_hist_{name}.csv", index=False, float_format="%.6f")
sct.iloc[::4].reset_index(drop=True).to_csv(OUT / "pascakalibrasi_scatter_plot.csv", index=False)
# 4) outlier boxplot Gambar 35 dengan kolom y=0.5 dan split per variabel
out_rows = []
for col, name in [("Temperature", "Suhu"), ("Humidity", "RH")]:
    vals = main_jk[col].to_numpy(float)
    q1, med, q3 = np.percentile(vals, [25, 50, 75])
    iqr = q3 - q1
    lo, hi = q1 - 1.5 * iqr, q3 + 1.5 * iqr
    for v in vals[(vals < lo) | (vals > hi)]:
        out_rows.append({"variabel": name, "nilai": round(float(v), 3), "y": 0.5})
out_df = pd.DataFrame(out_rows)
out_df.to_csv(OUT / "pascakalibrasi_outliers.csv", index=False)
for var, slug in [("Suhu", "suhu"), ("RH", "rh")]:
    out_df[out_df["variabel"] == var][["nilai", "y"]].to_csv(
        OUT / f"pascakalibrasi_outliers_{slug}.csv", index=False)
