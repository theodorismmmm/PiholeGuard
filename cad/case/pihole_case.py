import math
import sys
from pathlib import Path
import cadquery as cq

FLOOR_T = 2.0
WALL_T = 2.2
LID_T = 2.5
WALL = 8.5
OUTER_R = 8.0
CAV = (-4.0, -8.0, 124.5, 36.0)
OUT = (CAV[0] - WALL, CAV[1] - WALL, CAV[2] + WALL, CAV[3] + WALL)
MATE_Z = 27.0
Z_PI_BOT = 6.0
Z_HAT_BOT = Z_PI_BOT + 1.2 + 11.0
Z_HAT_TOP = Z_HAT_BOT + 1.6

PI_HOLES = [(3.5, 3.5), (61.5, 3.5), (3.5, 26.5), (61.5, 26.5)]
HAT_POSTS = [(67.5, 3.5), (67.5, 31.5)]
NAV = [(75.5, 17.5), (75.5, 9.0), (75.5, 26.0), (65.5, 17.5), (85.5, 17.5)]
PWR = (55.5, 10.5)
LEDS = [(68.0, 8.8), (85.0, 8.5)]
OLED_C = (32.5, 15.2)
OLED_VIEW = (34.0, 18.8)
BAT0 = (71.0, 0.4)
BAT = (52.5, 34.5)
USB_Y = 35 - 17.5
SW_X = 105.0
SD_Y = 35 - 16.9

M25_CLEAR = 2.7
M25_TAP = 2.2
M25_TAP_H = 10.0
M25_HEAD = 5.2
M25_HEAD_H = 1.8
BOSS_OD = 6.8
CORNER_BOSS = [
    (OUT[0] + 5.5, OUT[1] + 5.5),
    (OUT[2] - 5.5, OUT[1] + 5.5),
    (OUT[0] + 5.5, OUT[3] - 5.5),
    (OUT[2] - 5.5, OUT[3] - 5.5),
]
LIP_H = 1.8
LIP_CLEAR = 0.30
TOL = 0.35
FONT = "DejaVu Sans"


def hy(y):
    return 35 - y


def box(x0, y0, z0, x1, y1, z1):
    return (
        cq.Workplane("XY")
        .box(x1 - x0, y1 - y0, z1 - z0, centered=False)
        .translate((x0, y0, z0))
    )


def cyl(x, y, z0, z1, d):
    return (
        cq.Workplane("XY")
        .workplane(offset=z0)
        .center(x, y)
        .circle(d / 2)
        .extrude(z1 - z0)
    )


def rrect(x0, y0, x1, y1, r, z0, z1):
    r = max(0.01, min(r, (x1 - x0) / 2 - 0.001, (y1 - y0) / 2 - 0.001))
    s = (
        cq.Workplane("XY")
        .workplane(offset=z0)
        .center((x0 + x1) / 2, (y0 + y1) / 2)
        .rect(x1 - x0, y1 - y0)
        .extrude(z1 - z0)
    )
    return s.edges("|Z").fillet(r)


def outline(z0, z1, inset=0.0, r=OUTER_R):
    return rrect(
        OUT[0] + inset,
        OUT[1] + inset,
        OUT[2] - inset,
        OUT[3] - inset,
        max(0.01, r - inset),
        z0,
        z1,
    )


def union_all(parts):
    out = parts[0]
    for p in parts[1:]:
        out = out.union(p)
    return out


def cut_all(base, tools):
    for t in tools:
        base = base.cut(t)
    return base


def slot_xs(x0, x1, w, p):
    xs = []
    x = x0
    while x <= x1 - w + 1e-9:
        xs.append(x)
        x += p
    return xs


def slot_bar(x, y0, y1, w, z0, z1):
    return rrect(x, y0, x + w, y1, w / 2 - 0.01, z0, z1)


def slot_set(x0, y0, x1, y1, w, p, z0, z1):
    return [slot_bar(x, y0, y1, w, z0, z1) for x in slot_xs(x0, x1, w, p)]


def text_solid(txt, size, z0, depth, x, y, bold=False, rot=0, mirror=False):
    t = cq.Workplane("XY").text(
        txt,
        size,
        depth,
        font=FONT,
        kind="bold" if bold else "regular",
        halign="center",
        valign="center",
        combine=False,
    )
    if mirror:
        t = t.mirror("YZ")
    if rot:
        t = t.rotate((0, 0, 0), (0, 0, 1), rot)
    return t.translate((x, y, z0))


def poly_solid(pts, z0, z1):
    return (
        cq.Workplane("XY")
        .workplane(offset=z0)
        .polyline(pts)
        .close()
        .extrude(z1 - z0)
    )


def bottom_shell():
    z_top = MATE_Z
    shell = outline(0, z_top).cut(outline(FLOOR_T, z_top + 0.1, WALL_T))
    adds = []
    for x, y in PI_HOLES:
        adds.append(cyl(x, hy(y), FLOOR_T - 0.01, Z_PI_BOT, BOSS_OD))
    for x, y in HAT_POSTS:
        adds.append(cyl(x, hy(y), FLOOR_T - 0.01, Z_HAT_BOT, BOSS_OD))
    for x, y in CORNER_BOSS:
        adds.append(cyl(x, y, FLOOR_T - 0.01, MATE_Z, 8.2))
    bx, by = BAT0[0] - 1.2, BAT0[1] - 1.2
    rail = box(bx, by, FLOOR_T - 0.01, bx + BAT[0] + 2.4, by + BAT[1] + 2.4, FLOOR_T + 3.99)
    z_in = FLOOR_T - 0.01 + 1.0
    z_hi = z_in + 5
    rail = rail.cut(
        box(bx + 1.2 - TOL, by + 1.2 - TOL, z_in, bx + 1.2 + BAT[0] + TOL, by + 1.2 + BAT[1] + TOL, z_hi)
    )
    rail = rail.cut(
        box(bx + BAT[0] * 0.18, by - 0.5, z_in, bx + BAT[0] * 0.18 + BAT[0] * 0.64, by - 0.5 + BAT[1] + 3.4, z_hi)
    )
    rail = rail.cut(
        box(bx - 0.5, by + BAT[1] * 0.22, z_in, bx - 0.5 + BAT[0] + 3.4, by + BAT[1] * 0.22 + BAT[1] * 0.56, z_hi)
    )
    adds.append(rail)
    shell = union_all([shell] + adds)

    cuts = []
    for x, y in PI_HOLES + HAT_POSTS:
        cuts.append(cyl(x, hy(y), -0.1, Z_HAT_BOT + 0.3, M25_CLEAR))
        cuts.append(cyl(x, hy(y), -0.01, M25_HEAD_H, M25_HEAD))
    for x, y in CORNER_BOSS:
        cuts.append(cyl(x, y, MATE_Z - M25_TAP_H, MATE_Z + 0.2, M25_TAP))
    plen = WALL + WALL_T + 3
    cuts.append(box(CAV[2] - 0.2, USB_Y - 7.0, Z_HAT_TOP - 0.8, CAV[2] - 0.2 + plen, USB_Y + 7.0, Z_HAT_TOP + 4.4))
    cuts.append(box(SW_X - 6.0, CAV[3] - 0.2, Z_HAT_TOP - 1.2, SW_X + 6.0, CAV[3] - 0.2 + plen, Z_HAT_TOP + 4.6))
    cuts.append(box(OUT[0] - 1, SD_Y - 8.0, Z_PI_BOT - 0.6, OUT[0] - 1 + WALL_T + 5, SD_Y + 8.0, Z_PI_BOT + 3.2))
    cuts.append(box(8.5 - 1.5, OUT[1] - 1, Z_PI_BOT - 0.5, 8.5 - 1.5 + 10.5, OUT[1] - 1 + WALL_T + 5, Z_PI_BOT + 3.7))
    cuts.append(box(37 - 1.5, OUT[1] - 1, Z_PI_BOT - 0.5, 37 - 1.5 + 24.5, OUT[1] - 1 + WALL_T + 5, Z_PI_BOT + 3.7))
    cuts += slot_set(10, 7, 56, 28, 2.2, 4.4, -0.1, FLOOR_T + 0.1)
    shell = cut_all(shell, cuts)
    shell = shell.cut(text_solid("PiHoleGuard  v1.2", 2.4, FLOOR_T - 0.25, 0.3, -38, 31.0, bold=True, mirror=True).translate((76, 0, 0)))
    shell = shell.cut(text_solid("by theodorismmmm", 1.9, FLOOR_T - 0.25, 0.3, -38, 27.2, mirror=True).translate((76, 0, 0)))
    return shell.clean()


def shield_solid(cx, cy, z0, z1):
    outer = [(0, 3.6), (3.2, 2.6), (3.0, -0.6), (0, -3.6), (-3.0, -0.6), (-3.2, 2.6)]
    inner = [(0, 2.6), (2.3, 1.9), (2.1, -0.4), (0, -2.6), (-2.1, -0.4), (-2.3, 1.9)]
    o = poly_solid([(cx + a, cy + b) for a, b in outer], z0, z1)
    i = poly_solid([(cx + a, cy + b) for a, b in inner], z0 - 0.1, z1 + 0.1)
    return o.cut(i)


def top_lid():
    lid = outline(0, LID_T)
    lip_in = WALL_T * 0.45 + LIP_CLEAR
    lip = rrect(
        OUT[0] + lip_in,
        OUT[1] + lip_in,
        OUT[2] - lip_in,
        OUT[3] - lip_in,
        max(0.5, OUTER_R - 0.8) - lip_in,
        -LIP_H + 0.05,
        0.05,
    )
    lip_in2 = lip_in + 1.15
    lip = lip.cut(
        rrect(
            OUT[0] + lip_in2,
            OUT[1] + lip_in2,
            OUT[2] - lip_in2,
            OUT[3] - lip_in2,
            max(0.4, OUTER_R - 1.6) - lip_in2,
            -LIP_H - 0.1,
            0.2,
        )
    )
    lid = lid.union(lip)

    z0 = -LIP_H - 0.1
    z1 = LID_T + 0.1
    cuts = [
        rrect(
            OLED_C[0] - OLED_VIEW[0] / 2,
            OLED_C[1] - OLED_VIEW[1] / 2,
            OLED_C[0] + OLED_VIEW[0] / 2,
            OLED_C[1] + OLED_VIEW[1] / 2,
            1.5,
            z0,
            z1,
        )
    ]
    for x, y in NAV:
        cuts.append(cyl(x, hy(y), z0, z1, 6.8))
    cuts.append(cyl(PWR[0], hy(PWR[1]), z0, z1, 4.8))
    for x, y in LEDS:
        cuts.append(cyl(x, hy(y), z0, z1, 3.2))
    cuts += slot_set(-2, 9, 12, 28, 2.0, 4.0, z0, z1)
    cuts += slot_set(96, 8, 117, 27, 2.0, 4.0, z0, z1)
    for x, y in CORNER_BOSS:
        cuts.append(cyl(x, y, z0, z1, M25_CLEAR))
        cuts.append(cyl(x, y, LID_T - M25_HEAD_H, LID_T + 0.1, M25_HEAD))
    lid = cut_all(lid, cuts)

    ez = LID_T - 0.45
    ez1 = LID_T + 0.05
    ox, oy = OLED_C
    hw, hh = OLED_VIEW[0] / 2, OLED_VIEW[1] / 2
    ring = rrect(ox - hw - 2.3, oy - hh - 2.3, ox + hw + 2.3, oy + hh + 2.3, 3.3, ez, ez1).cut(
        rrect(ox - hw - 1.7, oy - hh - 1.7, ox + hw + 1.7, oy + hh + 1.7, 2.7, ez - 0.1, ez1 + 0.1)
    )
    eng = [ring, shield_solid(9.0, -7.5, ez, ez1)]
    eng.append(text_solid("PiHoleGuard", 4.0, ez, 0.5, 36.0, -7.5, bold=True))
    eng.append(text_solid("PWR", 1.8, ez, 0.5, PWR[0], hy(PWR[1]) - 5.2, bold=True))
    cx, cy = 75.5, hy(17.5)
    for a in (0, 90, 180, 270):
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        pts = [(0, 1.2), (0, -1.2), (1.3, 0)]
        eng.append(
            poly_solid(
                [(cx + (px + 7.6) * ca - py * sa, cy + (px + 7.6) * sa + py * ca) for px, py in pts],
                ez,
                ez1,
            )
        )
    eng.append(text_solid("BLOCK", 1.4, ez, 0.5, LEDS[0][0], hy(LEDS[0][1]) + 3.4, bold=True))
    eng.append(text_solid("CHG", 1.4, ez, 0.5, LEDS[1][0], hy(LEDS[1][1]) + 3.4, bold=True))
    eng.append(text_solid("USB-C", 1.6, ez, 0.5, CAV[2] - 4, USB_Y, bold=True, rot=90))
    eng.append(text_solid("OFF  |  ON", 1.6, ez, 0.5, SW_X, CAV[3] + 3.2, bold=True))
    eng.append(text_solid("UPS  1500 mAh", 2.0, ez, 0.5, 106.5, -7.5))
    lid = cut_all(lid, eng)
    return lid.clean()


def cap(d=6.2, fl=9.0, h=8.5):
    c = cq.Workplane("XY").circle(fl / 2).extrude(1.2)
    c = c.union(cq.Workplane("XY").circle(d / 2).extrude(h - 0.6))
    top = (
        cq.Workplane("XY")
        .workplane(offset=h - 0.6)
        .circle(d / 2)
        .workplane(offset=0.6)
        .circle((d - 1.0) / 2)
        .loft()
    )
    return c.union(top).clean()


def button_caps(layout="print"):
    caps = []
    spots = NAV + [PWR]
    for i, (x, y) in enumerate(spots):
        if i < len(NAV):
            c = cap()
        else:
            c = cap(d=4.4, fl=7.0)
        if layout == "print":
            c = c.translate((12.0 * i, 0, 0))
        else:
            c = c.translate((x, hy(y), Z_HAT_TOP + 5.0))
        caps.append(c)
    return union_all(caps)


def write_ascii_stl(shape, path, name, tol=0.03, ang=0.3):
    verts, tris = shape.val().tessellate(tol, ang)
    lines = ["solid " + name]
    for i, j, k in tris:
        p, q, r = verts[i], verts[j], verts[k]
        ux, uy, uz = q.x - p.x, q.y - p.y, q.z - p.z
        vx, vy, vz = r.x - p.x, r.y - p.y, r.z - p.z
        nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
        ln = math.sqrt(nx * nx + ny * ny + nz * nz) or 1.0
        lines.append("facet normal %.6f %.6f %.6f" % (nx / ln, ny / ln, nz / ln))
        lines.append("outer loop")
        for v in (p, q, r):
            lines.append("vertex %.5f %.5f %.5f" % (v.x, v.y, v.z))
        lines.append("endloop")
        lines.append("endfacet")
    lines.append("endsolid " + name)
    Path(path).write_text("\n".join(lines) + "\n")


def export(out_dir):
    out_dir = Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, shape in (
        ("pihole_case_bottom", bottom_shell()),
        ("pihole_case_lid", top_lid()),
        ("pihole_case_button_caps", button_caps("print")),
    ):
        cq.exporters.export(shape, str(out_dir / (name + ".step")))
        write_ascii_stl(shape, out_dir / (name + ".stl"), name)


if __name__ == "__main__":
    export(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).parent)
