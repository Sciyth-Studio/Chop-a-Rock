"""Red Dragon from the user's five-view reference (dragon_ref.webp), measured off the side and front views
at 21 px a stud: an upright S neck with one banded gold plate from the jaw down the throat, chest, belly
and under the tail, a high lofted head with an open toothed jaw, fangs, side amber slit eyes under a brow,
cheek frills and swept horns, thick column legs on wide feet with big cream talons, dense dark spikes
from the skull to a blade tail, and near-upright bat wings flared out 32 degrees. Standard quadruped rig."""
import math, os, sys
sys.path.insert(0, os.environ.get("STUD_KIT") or os.path.expanduser("~/.claude/skills/riptides-stud-builder/kit"))
import studkit as K
import parts
from run import finish

RED, RED_DK, GOLD, GOLD_DK = K.rgb("a8201c"), K.rgb("7a1714"), K.rgb("e0a33a"), K.rgb("b8792a")
BONE, SPIKE, WING, ARM = K.rgb("e9d3a8"), K.rgb("5e1414"), K.rgb("ef7426"), K.rgb("8c1a17")
EYE, SLIT, MOUTH = K.rgb("ffd21a"), K.rgb("16100c"), K.rgb("2a0c0c")
BANDS = [(GOLD_DK, [(0.0, v), (1.0, v), (1.0, v + 0.06), (0.0, v + 0.06)]) for v in (0.3, 0.62)]

K.new_scene()
m = K.Model("RedDragonRef", edge_paint=True)
m.bone("root", (0, 0, 0), (0, 0, 1))
m.bone("body", (0, 2.0, 6.0), (0, -2.0, 6.0), "root")
m.bone("head", (0, -6.4, 12.0), (0, -10.4, 11.8), "body")
m.bone("tail", (0, 2.5, 5.5), (0, 12.0, 3.0), "body")
for side, s in (("L", 1), ("R", -1)):
    m.bone(f"leg_front.{side}", (s * 2.95, -4.3, 6.0), (s * 2.95, -4.4, 1.1), "root")
    m.bone(f"leg_back.{side}", (s * 2.85, 0.6, 6.2), (s * 2.95, 1.5, 1.1), "root")
for leg in ("leg_front.L", "leg_front.R", "leg_back.L", "leg_back.R"):
    x, y, z = m.bones[leg][1]
    m.bone(leg.replace("leg", "foot"), (x, y, z), (x, y - 0.8, z), leg)
NECK = K.blend((-4.0, "body"), (-6.6, "head"))

# body: level back, rump dropping into the tail, a gold band along the belly sides
m.profile([(-3.0, 7.6), (2.1, 7.5), (3.1, 6.7), (3.1, 4.2), (2.1, 4.1), (-1.7, 4.4), (-4.0, 4.1), (-4.6, 5.2),
           (-4.2, 6.9)], 4.4, (0, 0, 0), RED, chamfer=0.1, colors={"+y": RED_DK})
m.profile([(-4.0, 3.95), (2.3, 4.0), (2.3, 5.1), (-3.6, 5.0)], 4.6, (0, 0, 0), GOLD, studs=True)

# neck: four segments from the chest up to the head, each with a gold front plate standing proud
front = [(-7.5, 11.3), (-7.3, 9.2), (-6.8, 6.8), (-6.0, 5.2), (-4.5, 4.1)]
back = [(-6.2, 12.7), (-5.6, 10.4), (-4.6, 8.7), (-3.6, 7.8), (-2.6, 7.4)]
for i, w in enumerate((2.5, 2.7, 3.2, 3.9)):
    m.profile([front[i], front[i + 1], back[i + 1], back[i]], w, (0, 0, 0), RED, bone=NECK)
    f0, f1 = front[i], front[i + 1]
    m.profile([(f0[0] - 0.25, f0[1]), (f1[0] - 0.25, f1[1]), (f1[0] + 0.7, f1[1] + 0.25), (f0[0] + 0.7, f0[1] + 0.25)],
              w * 0.82, (0, 0, 0), GOLD, paint={"-y": BANDS}, bone=NECK)

# head: lofted skull high on the neck, open dark-red jaw with a dark mouth between
m.loft([(-6.0, 2.6, 11.1, 13.2, None, 0.08), (-7.6, 2.5, 11.3, 13.2, None, 0.08),
        (-9.3, 2.0, 11.4, 12.35, None, 0.06), (-10.5, 1.6, 11.45, 12.1, None, 0.05)], RED, bone="head")
m.loft([(-6.4, 2.1, 10.5, 11.25, None, 0.06), (-8.8, 1.7, 10.8, 11.45, None, 0.05),
        (-10.2, 1.35, 10.95, 11.5, None, 0.04)], RED_DK, bone="head")
m.box((1.3, 3.4, 0.3), (0, -8.3, 11.33), MOUTH, bone="head", studs=False)
m.box((0.28, 0.32, 0.14), (0.42, -10.3, 12.12), MOUTH, bone="head", skip=("-z",), studs=False, mirror=True)


def half_w(y):
    for (y0, w0), (y1, w1) in (((-6.0, 1.3), (-7.6, 1.25)), ((-7.6, 1.25), (-9.3, 1.0)), ((-9.3, 1.0), (-10.5, 0.8))):
        if y1 <= y <= y0:
            return w0 + (w1 - w0) * (y - y0) / (y1 - y0)
    return 0.8


for y in (-7.0, -7.7, -8.4, -9.1):
    x = half_w(y) - 0.22
    m.hull([(x - 0.12, y - 0.12, 11.44), (x + 0.12, y - 0.12, 11.44), (x, y + 0.14, 11.44), (x, y, 11.08)], BONE,
           bone="head", studs=False, mirror=True)
m.hull([(0.52, -9.95, 11.47), (0.86, -9.95, 11.47), (0.7, -9.6, 11.47), (0.7, -9.85, 10.45)], BONE, bone="head",
       studs=False, mirror=True)
# side eyes under a brow ridge
m.profile([(-8.0, 12.15), (-8.95, 12.15), (-9.05, 12.45), (-8.1, 12.62)], 0.12, (1.17, 0, 0), EYE, bone="head",
          studs=False, mirror=True)
m.profile([(-8.42, 12.16), (-8.58, 12.16), (-8.6, 12.56), (-8.44, 12.6)], 0.08, (1.24, 0, 0), SLIT, bone="head",
          studs=False, mirror=True)
m.hull([(1.0, -7.6, 12.75), (1.32, -7.8, 12.65), (1.25, -9.1, 12.45), (0.9, -9.0, 12.72), (1.1, -7.8, 13.08)],
       RED_DK, bone="head", mirror=True)
# cheek frills off the back of the jaw, horns swept back off the skull
for (y0, z0), (y1, z1) in (((-6.6, 11.3), (-5.5, 10.8)), ((-6.4, 11.9), (-5.3, 11.7))):
    m.hull([(1.05, y0, z0 - 0.25), (1.05, y0, z0 + 0.25), (1.05, y0 - 0.45, z0), (1.6, y1, z1)], RED_DK, bone="head",
           studs=False, mirror=True)
parts.bar(m, (0.75, -6.8, 13.0), (1.0, -5.8, 14.4), 0.7, BONE, taper=0.72, studs=False, mirror=True, bone="head")
parts.bar(m, (1.0, -5.9, 14.35), (1.3, -4.7, 15.3), 0.52, BONE, taper=0.25, studs=False, mirror=True, bone="head")

# legs: thick columns, big upper arm and thigh, wide feet with three cream talons each (set wide, as the reference)
FX, FY, HY = 0.25, -0.3, -0.4      # outward shift of every leg, forward shift of the front and hind legs
fl = lambda pts: [(y + FY, z) for y, z in pts]
hl = lambda pts: [(y + HY, z) for y, z in pts]
m.profile(fl([(-4.0, 6.3), (-2.1, 5.8), (-2.4, 3.5), (-3.3, 3.0), (-5.1, 3.5), (-5.2, 5.1)]), 2.1, (2.6 + FX, 0, 0),
          RED, chamfer=0.08, bone=("leg_front.L", "leg_front.R"), mirror=True)
m.profile(fl([(-3.2, 3.8), (-3.15, 1.0), (-5.0, 1.0), (-5.05, 3.8)]), 1.9, (2.7 + FX, 0, 0), RED,
          bone=("leg_front.L", "leg_front.R"), mirror=True)
m.profile(hl([(-0.5, 6.6), (2.6, 6.2), (2.7, 3.5), (0.7, 2.9), (-0.7, 4.4)]), 2.3, (2.5 + FX, 0, 0), RED,
          chamfer=0.08, bone=("leg_back.L", "leg_back.R"), mirror=True)
m.profile(hl([(0.2, 3.6), (2.9, 3.4), (3.1, 1.0), (0.7, 1.0)]), 1.9, (2.7 + FX, 0, 0), RED,
          bone=("leg_back.L", "leg_back.R"), mirror=True)
for (y0, y1), name in (((-5.6 + FY, -3.0 + FY), "foot_front"), ((-0.6 + HY, 3.2 + HY), "foot_back")):
    bones = (f"{name}.L", f"{name}.R")
    m.profile([(x + FX, y) for x, y in ((1.5, y0 + 0.3), (1.75, y0), (3.65, y0), (3.9, y0 + 0.3), (3.8, y1), (1.6, y1))],
              1.15, (0, 0, 0.57), RED_DK, plane="xy", chamfer=0.06, bone=bones, skip=("-z",), mirror=True)
    for cx in (1.95 + FX, 2.7 + FX, 3.45 + FX):
        m.hull([(cx - 0.36, y0 + 0.4, 0.1), (cx + 0.36, y0 + 0.4, 0.1), (cx - 0.3, y0 + 0.4, 1.25),
                (cx + 0.3, y0 + 0.4, 1.25), (cx, y0 - 1.15, 0.03), (cx, y0 - 0.75, 0.6)], BONE, bone=bones,
               studs=False, mirror=True)

# tail: four tapering segments with a gold underside band, a dark blade at the tip
low = [(2.1, 3.8), (5.5, 3.0), (9.0, 2.3), (11.4, 2.0)]
up = [(2.1, 7.0), (5.5, 5.6), (9.0, 4.2), (11.4, 3.3)]
for i, w in enumerate((3.0, 2.2, 1.4)):
    m.profile([low[i], low[i + 1], up[i + 1], up[i]], w, (0, 0, 0), RED, bone="tail")
    (y0, z0), (y1, z1) = low[i], low[i + 1]
    m.profile([(y0, z0 - 0.08), (y1, z1 - 0.08), (y1, z1 + 0.6 - 0.15 * i), (y0, z0 + 0.9 - 0.15 * i)], w + 0.14,
              (0, 0, 0), GOLD, bone="tail")
m.profile([(11.0, 2.0), (11.2, 3.9), (13.9, 3.9), (12.4, 1.9)], 0.45, (0, 0, 0), SPIKE, chamfer=0.05, bone="tail",
          studs=False)

# spikes along the dorsal line, each standing out from the line and leaning toward the tail
dorsal = [(-6.4, 13.0), (-5.6, 10.4), (-4.6, 8.7), (-3.6, 7.8), (-2.6, 7.6), (2.1, 7.5), (3.1, 6.8), (5.5, 5.6),
          (9.0, 4.2), (11.2, 3.35)]
segs = [(a, b, math.dist(a, b)) for a, b in zip(dorsal, dorsal[1:])]
total = sum(d for _, _, d in segs)


def at(s):
    for (a, b, d) in segs:
        if s <= d:
            t = s / d
            p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
            tan = ((b[0] - a[0]) / d, (b[1] - a[1]) / d)
            return p, tan
        s -= d
    a, b, d = segs[-1]
    return b, ((b[0] - a[0]) / d, (b[1] - a[1]) / d)


n_sp = 22
for k in range(n_sp):
    s = 0.45 + k * (total - 0.9) / (n_sp - 1)
    (py, pz), (ty, tz) = at(s)
    ny, nz = -tz, ty
    # the reference's neck spikes are its biggest; its tail spikes small
    h = 1.35 if k == 0 else 1.9 if py < -2.6 else 1.3 if py < 2.6 else 1.0 - 0.5 * (py - 2.6) / 8.6
    half = 0.5
    (ay, az), _ = at(max(s - half, 0))
    (by, bz), _ = at(min(s + half, total))
    tip = (py + ny * h + ty * 0.35, pz + nz * h + tz * 0.35)
    bone = "head" if py < -5.6 else ("tail" if py > 2.6 else "body")
    m.profile([(ay - ny * 0.25, az - nz * 0.25), (by - ny * 0.25, bz - nz * 0.25), tip], 0.4, (0, 0, 0), SPIKE,
              bone=bone, studs=False)


# wings: side-view outline hinged at the shoulder top, flared out 32 degrees; arm, leading edge, fingers, claw
def strip(p0, p1, w):
    (y0, z0), (y1, z1) = p0, p1
    dy, dz = y1 - y0, z1 - z0
    n = math.hypot(dy, dz)
    oy, oz = -dz / n * w / 2, dy / n * w / 2
    return [(y0 + oy, z0 + oz), (y1 + oy, z1 + oz), (y1 - oy, z1 - oz), (y0 - oy, z0 - oz)]


PIV = (1.95, 0, 8.0)
W = lambda pts: [(y, z - PIV[2]) for y, z in pts]
ROT = (0, 24, -16)
# the leading edge bows up through a knuckle before dropping to the tip; finger bones poke past the membrane
WRIST, KNUCK, TIP, F1, F2 = (-0.1, 16.3), (5.8, 15.2), (13.2, 12.6), (4.2, 7.3), (9.8, 8.6)
ext = lambda p, d=0.6: (p[0] + (p[0] - WRIST[0]) / math.dist(p, WRIST) * d, p[1] + (p[1] - WRIST[1]) / math.dist(p, WRIST) * d)
m.profile(W([(-2.3, 8.0), WRIST, KNUCK, TIP, (11.7, 11.1), F2, (7.0, 10.1), F1, (1.4, 8.9), (-1.6, 7.7)]), 0.2, PIV,
          WING, rot=ROT, mirror=True)
m.profile(W(strip((-2.3, 7.9), WRIST, 1.0)), 0.55, PIV, ARM, rot=ROT, mirror=True)
m.profile(W(strip(WRIST, KNUCK, 0.62)), 0.45, PIV, ARM, rot=ROT, mirror=True)
m.profile(W(strip(KNUCK, TIP, 0.55)), 0.45, PIV, ARM, rot=ROT, mirror=True)
for tip in (F1, F2):
    m.profile(W(strip(WRIST, ext(tip), 0.42)), 0.4, PIV, ARM, rot=ROT, studs=False, mirror=True)
m.hull([(0.0, -0.9, 15.9 - 8.0), (0.0, -0.2, 16.2 - 8.0), (0.3, -0.6, 16.0 - 8.0), (-0.3, -0.6, 16.0 - 8.0),
        (0.0, -1.5, 17.1 - 8.0)], BONE, pos=PIV, rot=ROT, studs=False, mirror=True)

obj, maps = finish(m)
