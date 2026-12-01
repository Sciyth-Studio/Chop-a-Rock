"""Red Dragon, adult: a long heavy body with a deep chest, a long rising neck, a narrow lofted head with a
dark jaw, side-set amber slit eyes under a brow, two swept horns and cheek horns, rows of teeth, thick
muscled legs on clawed feet, a long tapering tail ending in a blade, big bat wings raised and swept back,
and dark spikes from the skull to the tail. No reference used. Rides the standard quadruped rig."""
import os, sys
sys.path.insert(0, os.environ.get("STUD_KIT") or os.path.expanduser("~/.claude/skills/riptides-stud-builder/kit"))
import studkit as K
import parts
from run import finish

RED, RED_DK, LEG, FOOT = K.rgb("b8231e"), K.rgb("7d1714"), K.rgb("9e1d19"), K.rgb("6b1411")
BELLY, BELLY_DK, BONE, SPIKE = K.rgb("dea13f"), K.rgb("b97a2a"), K.rgb("e8dcc0"), K.rgb("4a1013")
WING, ARM, EYE, SLIT, NOSE = K.rgb("d4642c"), K.rgb("6b1411"), K.rgb("ffc21a"), K.rgb("16100c"), K.rgb("2a0c0c")
BANDS = [(BELLY_DK, [(0.0, v), (1.0, v), (1.0, v + 0.04), (0.0, v + 0.04)]) for v in (0.2, 0.4, 0.6, 0.8)]

K.new_scene()
m = K.Model("RedDragonAdult", edge_paint=True)
m.bone("root", (0, 0, 0), (0, 0, 1))
m.bone("body", (0, 2.0, 5.0), (0, -2.0, 5.0), "root")
m.bone("head", (0, -6.6, 9.3), (0, -10.4, 9.2), "body")
m.bone("tail", (0, 3.4, 4.8), (0, 13.0, 1.6), "body")
for side, s in (("L", 1), ("R", -1)):
    m.bone(f"leg_front.{side}", (s * 1.9, -3.5, 5.6), (s * 1.9, -3.6, 0.5), "root")
    m.bone(f"leg_back.{side}", (s * 1.9, 2.4, 5.4), (s * 1.9, 2.9, 0.5), "root")
for leg in ("leg_front.L", "leg_front.R", "leg_back.L", "leg_back.R"):
    x, y, z = m.bones[leg][1]
    m.bone(leg.replace("leg", "foot"), (x, y, z), (x, y - 0.8, z), leg)

# body: deep chest high at the front, back sloping to the hips, gold underside with darker bands
m.profile([(3.6, 3.8), (3.7, 5.8), (0.0, 6.4), (-3.6, 6.8), (-4.9, 5.8), (-4.6, 3.4), (-1.5, 3.0)], 3.6,
          (0, 0, 0), RED, chamfer=0.12, colors={"+y": RED_DK, "-z": BELLY})
m.profile([(-4.35, 3.3), (-1.4, 2.85), (-1.4, 3.3), (-4.25, 3.7)], 3.0, (0, 0, -0.1), BELLY, chamfer=0.06)
m.profile([(-3.2, 3.6), (-5.05, 3.5), (-5.15, 5.9), (-3.4, 6.2)], 3.2, (0, 0, 0), RED, chamfer=0.1,
          colors={"-y": BELLY}, paint={"-y": BANDS})

# neck: two segments rising forward, a gold throat strip proud of the front edge
dors = [(-3.0, 6.7), (-5.0, 8.5), (-6.7, 10.0)]
vent = [(-4.9, 4.6), (-6.3, 6.8), (-7.5, 8.6)]
for i, w in enumerate((2.2, 1.8)):
    m.profile([vent[i], vent[i + 1], dors[i + 1], dors[i]], w, (0, 0, 0), RED, chamfer=0.06,
              bone=K.blend((-3.6, "body"), (-7.0, "head")))
    m.profile([(vent[i][0] - 0.2, vent[i][1] + 0.05), (vent[i + 1][0] - 0.2, vent[i + 1][1] + 0.05),
               (vent[i + 1][0] + 0.5, vent[i + 1][1] + 0.3), (vent[i][0] + 0.5, vent[i][1] + 0.3)], w * 0.7,
              (0, 0, 0), BELLY, bone=K.blend((-3.6, "body"), (-7.0, "head")))

# head: a lofted skull narrowing to the snout, a dark lower jaw, nostrils, teeth
m.loft([(-6.5, 2.0, 8.7, 10.2, None, 0.1), (-7.9, 1.95, 8.75, 10.45, None, 0.1), (-9.4, 1.5, 8.9, 9.85, None, 0.08),
        (-10.7, 1.2, 9.0, 9.45, None, 0.06)], RED, bone="head")
m.loft([(-6.7, 1.75, 7.95, 8.85, None, 0.06), (-8.8, 1.35, 8.35, 8.95, None, 0.05),
        (-10.3, 1.0, 8.6, 9.05, None, 0.04)], RED_DK, bone="head")
m.box((0.26, 0.3, 0.12), (0.3, -10.35, 9.48), NOSE, bone="head", skip=("-z",), studs=False, mirror=True)
for y, h in ((-10.25, 0.38), (-9.6, 0.3), (-8.9, 0.26)):
    m.hull([(0.62 - (y + 10.3) * 0.08, y - 0.13, 9.0), (0.62 - (y + 10.3) * 0.08, y + 0.13, 9.0),
            (0.45 - (y + 10.3) * 0.08, y, 9.0), (0.58 - (y + 10.3) * 0.08, y, 9.0 - h)], BONE, bone="head",
           studs=False, mirror=True)
# eyes on the sides under a heavy brow: amber plate, black slit
m.profile([(-7.35, 9.65), (-8.15, 9.65), (-8.3, 9.95), (-7.45, 10.12)], 0.12, (0.98, 0, 0), EYE, bone="head",
          studs=False, mirror=True)
m.profile([(-7.72, 9.66), (-7.86, 9.66), (-7.88, 10.08), (-7.74, 10.1)], 0.08, (1.05, 0, 0), SLIT, bone="head",
          studs=False, mirror=True)
m.hull([(0.75, -7.1, 10.25), (1.1, -7.2, 10.2), (1.05, -8.5, 10.05), (0.7, -8.4, 10.45), (0.85, -7.2, 10.55)],
       RED_DK, bone="head", mirror=True)
# horns: two big ones swept back and curling down, cheek horns off the jaw hinge
parts.bar(m, (0.7, -7.0, 10.2), (1.15, -5.2, 11.5), 0.62, BONE, taper=0.6, studs=False, mirror=True, bone="head")
parts.bar(m, (1.15, -5.3, 11.45), (1.3, -3.9, 11.1), 0.38, BONE, taper=0.3, studs=False, mirror=True, bone="head")
parts.bar(m, (0.95, -7.0, 8.6), (1.45, -5.7, 8.2), 0.36, BONE, taper=0.25, studs=False, mirror=True, bone="head")

# legs: thick muscled front legs and big hind thighs over stepped-back shins
upper = [(-2.5, 6.0), (-2.7, 3.6), (-3.1, 2.3), (-4.3, 2.4), (-4.7, 4.0), (-4.6, 6.2)]
fore = [(-3.0, 2.7), (-3.05, 0.45), (-4.25, 0.45), (-4.35, 2.7)]
thigh = [(4.1, 5.6), (3.0, 6.2), (1.1, 5.6), (0.9, 3.5), (2.0, 2.3), (3.7, 2.5), (4.2, 3.8)]
shin = [(2.3, 2.7), (3.75, 2.5), (3.5, 0.45), (2.4, 0.45)]
m.profile(upper, 1.75, (1.95, 0, 0), LEG, bone=("leg_front.L", "leg_front.R"), mirror=True)
m.profile(fore, 1.5, (1.95, 0, 0), LEG, bone=("leg_front.L", "leg_front.R"), mirror=True)
m.profile(thigh, 1.95, (2.0, 0, 0), RED, bone=("leg_back.L", "leg_back.R"), mirror=True)
m.profile(shin, 1.55, (2.0, 0, 0), LEG, bone=("leg_back.L", "leg_back.R"), mirror=True)
foot = [(-0.9, -0.3), (-0.82, -0.95), (0.0, -1.15), (0.82, -0.95), (0.9, -0.3), (0.75, 0.75), (-0.75, 0.75)]
talons = [(-0.85, -0.75), (-0.66, -1.65), (-0.36, -0.9), (0.0, -1.8), (0.36, -0.9), (0.66, -1.65), (0.85, -0.75)]
for (fx, fy), name in (((1.95, -3.65), "foot_front"), ((2.0, 2.95), "foot_back")):
    bones = (f"{name}.L", f"{name}.R")
    m.profile([(fx + x, fy + y) for x, y in foot], 0.55, (0, 0, 0.27), FOOT, plane="xy", chamfer=0.05, bone=bones,
              skip=("-z",), mirror=True)
    m.profile([(fx + x, fy + y) for x, y in talons], 0.28, (0, 0, 0.15), BONE, plane="xy", bone=bones, studs=False,
              mirror=True)

# tail: four tapering segments with a gold underside strip, ending in a dark blade
low = [(3.2, 3.8), (5.2, 3.25), (7.4, 2.5), (9.5, 1.8), (11.5, 1.3)]
up = [(3.2, 5.8), (5.2, 4.95), (7.4, 3.8), (9.5, 2.8), (11.5, 1.9)]
for i, w in enumerate((2.5, 1.95, 1.45, 0.95)):
    m.profile([low[i], low[i + 1], up[i + 1], up[i]], w, (0, 0, 0), RED, bone="tail")
m.profile([(11.1, 1.6), (12.3, 2.75), (13.9, 1.6), (12.3, 0.6)], 0.35, (0, 0, 0), SPIKE, chamfer=0.05, bone="tail",
          studs=False)

# spikes from the back of the skull to the tail, biggest over the shoulders
spine = [(-7.0, 10.2), (-6.7, 10.0), (-5.0, 8.5), (-3.0, 6.7), (-3.6, 6.8), (0.0, 6.4), (3.7, 5.8), (5.2, 4.95),
         (8.1, 3.7), (10.6, 2.65), (12.9, 1.75)]
spine = sorted(spine)


def top_z(y):
    for (y0, z0), (y1, z1) in zip(spine, spine[1:]):
        if y0 <= y <= y1:
            return z0 + (z1 - z0) * (y - y0) / ((y1 - y0) or 1)
    return spine[-1][1]


for y, h, bone in ((-6.2, 0.6, "head"), (-5.2, 0.75, "body"), (-4.2, 0.9, "body"), (-2.8, 1.15, "body"),
                   (-1.3, 1.2, "body"), (0.2, 1.15, "body"), (1.7, 1.05, "body"), (3.1, 0.95, "body"),
                   (4.6, 0.85, "tail"), (6.1, 0.75, "tail"), (7.6, 0.6, "tail"), (9.0, 0.48, "tail"), (10.3, 0.38, "tail")):
    half = 0.5 if y > -4 else 0.38
    a, b = y - half, y + half
    m.profile([(a, top_z(a) - 0.2), (b, top_z(b) - 0.2), (y + half * 0.8, top_z(y) + h)], 0.36, (0, 0, 0), SPIKE,
              bone=bone, studs=False)


# wings: big bat wings raised off the shoulders and swept back, a dark arm along the top, three finger bones
def strip(p0, p1, w):
    (x0, z0), (x1, z1) = p0, p1
    dx, dz = x1 - x0, z1 - z0
    n = (dx * dx + dz * dz) ** 0.5
    ox, oz = -dz / n * w / 2, dx / n * w / 2
    return [(x0 + ox, z0 + oz), (x1 + ox, z1 + oz), (x1 - ox, z1 - oz), (x0 - ox, z0 - oz)]


WPOS, WROT = (0, -2.2, 0), (0, 0, 38)
ELBOW = (5.0, 11.2)
m.profile([(1.5, 5.9), (1.5, 6.7), ELBOW, (10.2, 10.0), (9.2, 7.5), (8.0, 8.4), (7.0, 6.4), (5.6, 7.5), (4.4, 5.4),
           (3.2, 6.2)], 0.18, WPOS, WING, plane="xz", rot=WROT, mirror=True)
m.profile([(1.4, 6.2), (1.4, 6.9), (5.05, 11.7), (10.6, 10.3), (10.3, 9.8), (4.95, 11.0)], 0.42, WPOS, ARM,
          plane="xz", rot=WROT, mirror=True)
for tip in ((9.2, 7.5), (7.0, 6.4), (4.4, 5.4)):
    m.profile(strip(ELBOW, tip, 0.3), 0.32, WPOS, ARM, plane="xz", rot=WROT, studs=False, mirror=True)
m.hull([(4.75, 0, 11.4), (5.25, 0, 11.4), (5.0, 0, 12.35), (5.0, 0.25, 11.5), (5.0, -0.25, 11.5)], BONE, pos=WPOS,
       rot=WROT, studs=False, mirror=True)

obj, maps = finish(m)
