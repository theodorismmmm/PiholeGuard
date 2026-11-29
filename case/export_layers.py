#!/usr/bin/env python3
"""Export every acrylic layer: DXF (layers CUT=red / ENGRAVE=blue) + SVG (red 0.01 mm hairline cut, blue engrave fill)
plus a nested sheet layout and PNG previews.  Needs OpenSCAD 2021+ and ezdxf."""
import subprocess, os, re, ezdxf
from ezdxf.addons import Importer
HERE = os.path.dirname(os.path.abspath(__file__)); os.chdir(HERE)
OSC = os.environ.get("OPENSCAD", "openscad")
LAYERS = ["BOTTOM"] + [f"F{i}" for i in range(1, 9)] + ["TOP", "TOP_NOWINDOW"]
ENGR = {"BOTTOM", "TOP", "TOP_NOWINDOW"}
os.makedirs("dxf", exist_ok=True); os.makedirs("svg", exist_ok=True); os.makedirs("tmp", exist_ok=True)
def scad(layer, mode, out):
    subprocess.run([OSC, "-o", out, "-D", f'layer="{layer}"', "-D", f'mode="{mode}"', "pihole_acrylic_case.scad"], check=True, capture_output=True)
def svg_paths(f):
    s = open(f).read(); return re.findall(r'<path d="([^"]+)"', s, re.S), re.search(r'viewBox="([^"]+)"', s).group(1)
def polys_from_dxf(f):
    d = ezdxf.readfile(f); out = []
    for e in d.modelspace():
        if e.dxftype() == "LWPOLYLINE": pts = [(p[0], p[1]) for p in e.get_points()]; out.append(pts + ([pts[0]] if e.closed else []))
        elif e.dxftype() == "POLYLINE": pts = [(v.dxf.location.x, v.dxf.location.y) for v in e.vertices]; out.append(pts + ([pts[0]] if e.is_closed else []))
        elif e.dxftype() == "LINE": out.append([(e.dxf.start.x, e.dxf.start.y), (e.dxf.end.x, e.dxf.end.y)])
    return out
summary = []
for L in LAYERS:
    scad(L, "cut", f"tmp/{L}_cut.dxf"); scad(L, "cut", f"tmp/{L}_cut.svg")
    has_e = L in ENGR
    if has_e: scad(L, "engrave", f"tmp/{L}_eng.dxf"); scad(L, "engrave", f"tmp/{L}_eng.svg")
    # ---- DXF with named layers + colours (R12-compatible polylines) ----
    doc = ezdxf.new("R2010", setup=False); doc.units = ezdxf.units.MM
    doc.layers.add("CUT", color=1); doc.layers.add("ENGRAVE", color=5)
    msp = doc.modelspace(); n_cut = 0
    for pts in polys_from_dxf(f"tmp/{L}_cut.dxf"): msp.add_lwpolyline(pts, dxfattribs={"layer": "CUT", "color": 1}); n_cut += 1
    if has_e:
        for pts in polys_from_dxf(f"tmp/{L}_eng.dxf"): msp.add_lwpolyline(pts, dxfattribs={"layer": "ENGRAVE", "color": 5})
    doc.saveas(f"dxf/{L}.dxf")
    # ---- SVG: cut = red hairline (#FF0000, 0.01 mm), engrave = blue filled areas (#0000FF) ----
    cut, vb = svg_paths(f"tmp/{L}_cut.svg"); eng = svg_paths(f"tmp/{L}_eng.svg")[0] if has_e else []
    x, y, w, h = map(float, vb.split())
    body = ''.join(f'<path d="{d}" fill="none" stroke="#FF0000" stroke-width="0.01"/>' for d in cut)
    ebody = ''.join(f'<path d="{d}" fill="#0000FF" fill-rule="evenodd" stroke="none"/>' for d in eng)
    open(f"svg/{L}.svg", "w").write(f'<?xml version="1.0"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="{w}mm" height="{h}mm" viewBox="{x} {y} {w} {h}">'
        f'<title>{L} - 3 mm acrylic</title><g id="ENGRAVE">{ebody}</g><g id="CUT">{body}</g></svg>')
    summary.append((L, n_cut, len(eng)))
for r in summary: print("%-13s cut contours %3d   engrave paths %3d" % r)
# ---------------- nested sheets (Formulor formats) ----------------
import math
def ents(L):
    d = ezdxf.readfile(f"dxf/{L}.dxf"); return [(e.dxf.layer, [(p[0], p[1]) for p in e.get_points()], e.closed) for e in d.modelspace().query("LWPOLYLINE")]
def bbox(es):
    xs = [p[0] for _, pts, _ in es for p in pts]; ys = [p[1] for _, pts, _ in es for p in pts]; return min(xs), min(ys), max(xs), max(ys)
def sheet(name, W, H, parts, cols):
    doc = ezdxf.new("R2010", setup=False); doc.units = ezdxf.units.MM
    doc.layers.add("CUT", color=1); doc.layers.add("ENGRAVE", color=5); doc.layers.add("SHEET", color=8)
    msp = doc.modelspace(); msp.add_lwpolyline([(0,0),(W,0),(W,H),(0,H)], close=True, dxfattribs={"layer":"SHEET"})
    svg_c, svg_e = [], []; m = 5.0; g = 3.0; cutlen = 0.0
    for k, L in enumerate(parts):
        es = ents(L); x0, y0, x1, y1 = bbox(es); w, h = x1-x0, y1-y0
        ox = m + (k % cols) * (w + g) - x0; oy = m + (k // cols) * (h + g) - y0
        msp.add_text(L, height=3, dxfattribs={"layer": "SHEET", "insert": (ox + x0 + 2, oy + y0 + h/2)}) if False else None
        svg_e_part = []
        for lay, pts, cl in es:
            P = [(x+ox, y+oy) for x, y in pts]
            msp.add_lwpolyline(P, close=cl, dxfattribs={"layer": lay, "color": 1 if lay=="CUT" else 5})
            d = "M " + " L ".join(f"{x:.3f},{H-y:.3f}" for x, y in P) + (" Z" if cl else "")
            if lay == "CUT":
                svg_c.append(d); Q = P + ([P[0]] if cl else []); cutlen += sum(math.dist(Q[i], Q[i+1]) for i in range(len(Q)-1))
            else: svg_e_part.append(d)
        if svg_e_part: svg_e.append(" ".join(svg_e_part))
    doc.saveas(f"sheets/{name}.dxf")
    open(f"sheets/{name}.svg", "w").write(f'<?xml version="1.0"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="{W}mm" height="{H}mm" viewBox="0 0 {W} {H}">'
        f'<g id="ENGRAVE">' + "".join(f'<path d="{d}" fill="#0000FF" fill-rule="evenodd"/>' for d in svg_e) + '</g>'
        f'<g id="CUT">' + "".join(f'<path d="{d}" fill="none" stroke="#FF0000" stroke-width="0.01"/>' for d in svg_c) + '</g></svg>')
    print(f"{name}: {len(parts)} parts on {W}x{H} mm, cut length {cutlen/1000:.2f} m")
os.makedirs("sheets", exist_ok=True)
sheet("CLEAR_3mm_P2_384x384", 384, 384, ["BOTTOM"] + [f"F{i}" for i in range(1, 9)], 2)
sheet("SMOKED_GREY_3mm_P1_181x181", 181, 181, ["TOP", "TOP_NOWINDOW"], 1)
