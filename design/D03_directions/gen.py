"""Sinh 3 mockup hướng thiết kế (G1) cho màn Trang chủ, khung 360x800 dp."""
import math, pathlib

FONT = "../../mobile/assets/fonts"
I = {
 "camera":'<path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z"/><circle cx="12" cy="13" r="3"/>',
 "home":'<path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><path d="M9 22V12h6v10"/>',
 "scan":'<path d="M3 7V5a2 2 0 0 1 2-2h2M17 3h2a2 2 0 0 1 2 2v2M21 17v2a2 2 0 0 1-2 2h-2M7 21H5a2 2 0 0 1-2-2v-2"/><path d="M8 14s1.5 2 4 2 4-2 4-2M9 9h.01M15 9h.01"/>',
 "chart":'<path d="M3 3v18h18M18 17V9M13 17V5M8 17v-3"/>',
 "bag":'<path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><path d="M3 6h18M16 10a4 4 0 0 1-8 0"/>',
 "user":'<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
 "history":'<path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5M12 7v5l4 2"/>',
 "info":'<circle cx="12" cy="12" r="10"/><path d="M12 16v-4M12 8h.01"/>',
 "chev":'<path d="m9 18 6-6-6-6"/>',
}
def ic(n, s=20): return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">{I[n]}</svg>'

def ring(score, size, stroke, track, color, num_font, num_color, label, label_color):
    r=(size-stroke)/2; c=2*math.pi*r; off=c*(1-score/100)
    return f'''<div class="ring" style="width:{size}px;height:{size}px">
<svg width="{size}" height="{size}"><circle cx="{size/2}" cy="{size/2}" r="{r}" fill="none" stroke="{track}" stroke-width="{stroke}"/>
<circle cx="{size/2}" cy="{size/2}" r="{r}" fill="none" stroke="{color}" stroke-width="{stroke}" stroke-linecap="round" stroke-dasharray="{c}" stroke-dashoffset="{off}" transform="rotate(-90 {size/2} {size/2})"/></svg>
<div class="ringin"><div style="font-family:{num_font};font-size:{size*0.36}px;font-weight:600;color:{num_color};line-height:1">{score}</div><div style="font-size:12px;color:{label_color};margin-top:4px">{label}</div></div></div>'''

SHORT=[("history","Lịch sử"),("camera","Cách chụp ảnh"),("bag","Sản phẩm"),("info","Về ứng dụng")]
RECENT=[("Hôm nay, 12:57","5 vùng",53,"Trung bình"),("13/12, 08:20","6 vùng",47,"Trung bình")]
NAV=[("home","Trang chủ"),("scan","Phân tích"),("chart","Lịch sử"),("bag","Sản phẩm"),("user","Tài khoản")]

def page(d):
    c=d["c"]
    css=f'''
@font-face{{font-family:BVP;src:url({FONT}/BeVietnamPro-Regular.ttf);font-weight:400}}
@font-face{{font-family:BVP;src:url({FONT}/BeVietnamPro-Medium.ttf);font-weight:500}}
@font-face{{font-family:BVP;src:url({FONT}/BeVietnamPro-SemiBold.ttf);font-weight:600}}
@font-face{{font-family:Lora;src:url({FONT}/Lora-Medium.ttf);font-weight:500}}
@font-face{{font-family:Lora;src:url({FONT}/Lora-SemiBold.ttf);font-weight:600}}
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:360px;height:800px;overflow:hidden;background:{c["bg"]};color:{c["ink"]};font-family:BVP;font-size:14px;position:relative}}
.status{{height:28px;display:flex;justify-content:space-between;padding:6px 18px;font-size:12px;color:{c["muted"]}}}
.wrap{{padding:8px 20px 0}}
.date{{font-size:13px;color:{c["muted"]}}}
.hello{{font-family:{d["title_font"]};font-weight:600;font-size:{d["hello_size"]}px;line-height:1.2;margin-top:6px;letter-spacing:{d.get("ls","0")}}}
.sub{{color:{c["muted"]};margin-top:4px}}
.card{{background:{c["card"]};border:{c["border"]};border-radius:{d["radius"]}px}}
.ring{{position:relative;flex:none}} .ringin{{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center}}
.cta{{display:flex;align-items:center;justify-content:center;gap:8px;height:50px;border-radius:{d["cta_radius"]}px;background:{c["primary"]};color:{c["on_primary"]};font-weight:600;font-size:15px}}
.h2{{font-weight:600;font-size:15px;margin:22px 0 10px}}
.muted{{color:{c["muted"]}}}
.nav{{position:absolute;left:0;right:0;bottom:0;height:68px;background:{c["nav"]};border-top:1px solid {c["line"]};display:flex}}
.nav div{{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:11px;color:{c["muted"]}}}
.nav .on{{color:{c["primary_text"]};font-weight:600}}
.pill{{padding:2px 16px;border-radius:99px;background:{c["tint"]};color:{c["primary_text"]}}}
.row{{display:flex;align-items:center;gap:12px}}
'''
    score_block=d["score"](c)
    body=f'''<div class="status"><span>9:41</span><span>●●● 100%</span></div>
<div class="wrap">
<div class="date">Thứ Tư, 16 tháng 12</div>
<div class="hello">Chào Lan Anh</div>
<div class="sub">Hôm nay làn da của bạn thế nào?</div>
{score_block}
<div class="h2">Lối tắt</div>
{d["shortcuts"](c)}
<div class="h2">Gần đây</div>
{d["recent"](c)}
</div>
<div class="nav">{"".join(f'<div class="{"on" if i==0 else ""}"><span class="{"pill" if i==0 else ""}">{ic(n,22)}</span>{t}</div>' for i,(n,t) in enumerate(NAV))}</div>'''
    return f'<!DOCTYPE html><html lang="vi"><head><meta charset="utf-8"><style>{css}</style></head><body>{body}</body></html>'

# ---------- A: Nhật ký da ----------
A=dict(name="a_nhat_ky_da",title_font="Lora",hello_size=30,radius=20,cta_radius=99,c=dict(
 bg="#F8F3F1",card="#FFFFFF",border="1px solid #EFE4E2",line="#EFE4E2",ink="#33242A",muted="#85717A",
 primary="#A8475F",on_primary="#FFFFFF",primary_text="#A8475F",tint="#F6E6E8",good="#5F8570",nav="#FFFFFF"))
A["score"]=lambda c: f'''<div class="card" style="margin-top:18px;padding:18px">
<div class="row">{ring(53,104,5,"#F1E6E5",c["primary"],"Lora",c["ink"],"Trung bình",c["muted"])}
<div><div style="font-weight:600">5 vùng cần chăm sóc</div><div class="muted" style="font-size:13px;margin-top:4px">Lần soi gần nhất hôm nay, 12:57</div>
<div style="margin-top:10px;font-size:13px;color:{c["good"]}">Tăng 6 điểm so với lần trước</div></div></div>
<div class="cta" style="margin-top:16px">{ic("camera",18)}Soi da ngay</div></div>'''
A["shortcuts"]=lambda c: '<div class="card">'+"".join(f'<div class="row" style="padding:13px 16px;{"border-top:1px solid #EFE4E2" if i else ""}"><span style="color:{c["primary"]}">{ic(n,19)}</span><span style="flex:1">{t}</span><span class="muted">{ic("chev",16)}</span></div>' for i,(n,t) in enumerate(SHORT[:3]))+'</div>'
A["recent"]=lambda c: '<div class="card">'+"".join(f'<div class="row" style="padding:12px 16px;{"border-top:1px solid #EFE4E2" if i else ""}"><div style="flex:1"><div style="font-weight:500">{w}</div><div class="muted" style="font-size:12px">{z}</div></div><div style="text-align:right"><div style="font-family:Lora;font-size:22px;font-weight:600">{s}</div><div class="muted" style="font-size:11px">{g}</div></div></div>' for i,(w,z,s,g) in enumerate(RECENT[:1]))+'</div>'

# ---------- B: Dịu nhẹ (phòng khám) ----------
B=dict(name="b_diu_nhe",title_font="BVP",hello_size=24,radius=16,cta_radius=14,ls="-0.2px",c=dict(
 bg="#FFFFFF",card="#F6F2F8",border="0",line="#EEE8F1",ink="#2E2635",muted="#776C82",
 primary="#7B5C8E",on_primary="#FFFFFF",primary_text="#6E4F82",tint="#EEE5F3",good="#3F7F6B",nav="#FFFFFF"))
def b_score(c):
    return f'''<div class="card" style="margin-top:18px;padding:18px">
<div class="row" style="justify-content:space-between;align-items:flex-end"><div><div class="muted" style="font-size:13px">Điểm da gần nhất</div>
<div style="font-size:44px;font-weight:600;line-height:1.1;color:{c["ink"]}">53<span class="muted" style="font-size:16px;font-weight:400"> /100</span></div></div>
<div style="padding:5px 12px;border-radius:99px;background:#fff;font-size:12px;font-weight:600;color:{c["primary_text"]}">Trung bình</div></div>
<div style="height:8px;border-radius:99px;background:#E4DBEA;margin-top:12px;overflow:hidden"><div style="width:53%;height:100%;background:{c["primary"]};border-radius:99px"></div></div>
<div class="row" style="justify-content:space-between;margin-top:10px;font-size:12px"><span class="muted">5 vùng cần chăm sóc</span><span style="color:{c["good"]};font-weight:500">+6 so với lần trước</span></div>
<div class="cta" style="margin-top:16px">{ic("camera",18)}Soi da ngay</div></div>'''
B["score"]=b_score
B["shortcuts"]=lambda c: '<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">'+"".join(f'<div class="card" style="padding:14px;display:flex;flex-direction:column;gap:10px"><span style="width:34px;height:34px;border-radius:10px;background:#fff;display:flex;align-items:center;justify-content:center;color:{c["primary"]}">{ic(n,18)}</span><span style="font-weight:500">{t}</span></div>' for n,t in SHORT[:2])+'</div>'
B["recent"]=lambda c: "".join(f'<div class="row" style="padding:10px 0;border-bottom:1px solid {c["line"]}"><span style="width:38px;height:38px;border-radius:12px;background:{c["tint"]};display:flex;align-items:center;justify-content:center;font-weight:600;color:{c["primary_text"]}">{s}</span><div style="flex:1"><div style="font-weight:500">{w}</div><div class="muted" style="font-size:12px">{z}, {g.lower()}</div></div><span class="muted">{ic("chev",16)}</span></div>' for w,z,s,g in RECENT[:1])

# ---------- C: Sắc đêm ----------
C=dict(name="c_sac_dem",title_font="Lora",hello_size=30,radius=22,cta_radius=99,c=dict(
 bg="#211820",card="#2C2129",border="1px solid #3A2D37",line="#3A2D37",ink="#F4EAE6",muted="#B9A6AE",
 primary="#E2C08F",on_primary="#2A1C14",primary_text="#E2C08F",tint="#3B2E2F",good="#A3C7AB",nav="#1B1319"))
C["score"]=lambda c: f'''<div class="card" style="margin-top:18px;padding:20px;text-align:center">
<div style="display:flex;justify-content:center">{ring(53,148,3,"#3E313A",c["primary"],"Lora",c["ink"],"Trung bình",c["muted"])}</div>
<div style="margin-top:12px">5 vùng cần chăm sóc</div><div style="font-size:13px;color:{c["good"]};margin-top:2px">Tăng 6 điểm so với lần trước</div>
<div class="cta" style="margin-top:16px">{ic("camera",18)}Soi da ngay</div></div>'''
C["shortcuts"]=lambda c: '<div style="display:flex;gap:8px;flex-wrap:wrap">'+"".join(f'<span class="row" style="gap:6px;padding:9px 14px;border:1px solid {c["line"]};border-radius:99px;font-size:13px"><span style="color:{c["primary"]}">{ic(n,16)}</span>{t}</span>' for n,t in SHORT[:3])+'</div>'
C["recent"]=lambda c: '<div class="card">'+"".join(f'<div class="row" style="padding:12px 16px"><div style="flex:1"><div style="font-weight:500">{w}</div><div class="muted" style="font-size:12px">{z}</div></div><div style="font-family:Lora;font-size:22px;font-weight:600;color:{c["primary"]}">{s}</div></div>' for w,z,s,g in RECENT[:1])+'</div>'

for d in (A,B,C):
    pathlib.Path(d["name"]+".html").write_text(page(d),encoding="utf-8")
    print(d["name"])
