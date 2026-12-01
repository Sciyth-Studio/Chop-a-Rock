"""Red Dragon, four legs, built without a reference from the lion's body, legs and tail: a raised neck,
a long snout with a gold jaw and white fangs, swept-back horns, a row of dark back spikes running down
to a spade tail, cream claws, and bat wings (gold membrane on dark red arms) raked back on the body bone
so the quadruped Walk and Idle still apply."""
import os, sys
sys.path.insert(0, os.environ.get("STUD_KIT") or os.path.expanduser("~/.claude/skills/riptides-stud-builder/kit"))
import studkit as K
import parts
from run import finish

RED, RED_DK, LEG, PAW = K.rgb("d93a2f"), K.rgb("a8261f"), K.rgb("bf2e25"), K.rgb("8f201b")
BELLY, HORN, CLAW, SPIKE = K.rgb("f4c35a"), K.rgb("f3e4c2"), K.rgb("f7ecd4"), K.rgb("6e1a1f")
WING, ARM, NOSE, WHITE, PUPIL = K.rgb("f2953a"), K.rgb("8f201b"), K.rgb("3a1414"), K.rgb("ffffff"), K.rgb("1a1919")

BANDS = [(K.rgb("e0a23f"), [(0.0, v), (1.0, v), (1.0, v + 0.05), (0.0, v + 0.05)]) for v in (0.24, 0.48, 0.72)]

K.new_scene()
m = K.Model("RedDragon", edge_paint=True)
m.bone("root", (0, 0, 0), (0, 0, 1))
m.bone("body", (0, 1.0, 2.7), (0, -1.0, 2.7), "root")
m.bone("head", (0, -2.6, 5.4), (0, -4.4, 5.8), "body")
m.bone("tail", (0, 2.2, 3.3), (0, 6.6, 2.2), "body")
for side, s in (("L", 1), ("R", -1)):
    m.bone(f"leg_front.{side}", (s * 1.06, -1.45, 3.0), (s * 1.06, -1.45, 0.3), "root")
    m.bone(f"leg_back.{side}", (s * 1.03, 1.5, 3.2), (s * 1.03, 1.5, 0.3), "root")
for leg in ("leg_front.L", "leg_front.R", "leg_back.L", "leg_back.R"):
    x, y, z = m.bones[leg][1]
    m.bone(leg.replace("leg", "foot"), (x, y, z), (x, y - 0.6, z), leg)

# body (the lion's), gold underside; chest block with a gold front
m.profile([(2.18, 1.95), (2.3, 2.78), (2.3, 3.875), (-2.44, 3.875), (-2.44, 2.73), (-1.75, 1.49)], 2.27, (0, 0, 0),
          RED, chamfer=0.1, colors={"+y": RED_DK, "-z": BELLY})
m.profile([(-2.45, 1.62), (-0.2, 1.62), (-0.45, 4.0), (-2.5, 4.0)], 2.5, (0, 0, 0), RED, chamfer=0.1,
          colors={"-y": BELLY, "-z": BELLY}, paint={"-y": BANDS})

# neck: a slanted side outline from the chest up to the back of the head, bending between body and head
m.profile([(-2.2, 2.9), (-0.9, 3.7), (-2.6, 6.3), (-3.6, 5.0)], 1.6, (0, 0, 0), RED, chamfer=0.06,
          colors={"-y": BELLY}, bone=K.blend((-1.2, "body"), (-3.0, "head")))

# head: front outline pushed back, long snout, gold lower jaw, fangs, nostrils
m.profile([(0.95, 4.7), (1.42, 5.2), (1.35, 7.1), (-1.35, 7.1), (-1.42, 5.2), (-0.95, 4.7)], 2.2,
          (0, -3.45, 0), RED, plane="xz", colors={"+x": RED_DK, "-x": RED_DK}, bone="head")
m.profile([(-4.35, 4.85), (-6.1, 4.95), (-6.1, 5.6), (-4.35, 6.1)], 1.8, (0, 0, 0), RED, chamfer=0.05,
          bone="head", skip=("+y",))
m.profile([(-4.35, 4.4), (-5.75, 4.5), (-5.75, 4.95), (-4.35, 4.95)], 1.5, (0, 0, 0), BELLY, chamfer=0.04,
          bone="head", skip=("+y",))
m.box((0.26, 0.1, 0.22), (0.42, -6.13, 5.38), NOSE, bone="head", skip=("+y",), studs=False, mirror=True)
m.hull([(0.75, -5.87, 4.97), (0.43, -5.87, 4.97), (0.59, -5.62, 4.97), (0.61, -5.83, 4.45)], WHITE, bone="head",
       studs=False, mirror=True)
# eyes above the snout, fierce brow
parts.eyes(m, -4.55, 6.47, gap=0.45, size=(0.66, 0.66), brow=0.14)
# horns swept back off the top corners
parts.bar(m, (0.85, -3.2, 6.9), (1.3, -1.45, 8.15), 0.52, HORN, taper=0.3, studs=False, mirror=True, bone="head")

# legs and paws (the lion's), cream claws
front = [(-1.06, 3.34), (-0.82, 3.1), (-0.79, 1.85), (-0.79, 0.3), (-1.97, 0.3), (-1.97, 1.85), (-2.11, 2.98),
         (-1.8, 3.34)]
thigh = [(2.2, 1.33), (2.24, 3.5), (1.45, 3.72), (0.72, 3.45), (0.72, 1.88), (1.06, 1.33)]
shin = [(1.06, 0.3), (2.12, 0.3), (2.18, 1.45), (1.06, 1.45)]
m.profile(front, 0.7, (1.06, 0, 0), LEG, chamfer=0.05, bone=("leg_front.L", "leg_front.R"), mirror=True)
m.profile(thigh, 1.01, (1.03, 0, 0), LEG, chamfer=0.06, bone=("leg_back.L", "leg_back.R"), mirror=True)
m.profile(shin, 0.9, (1.03, 0, 0), LEG, chamfer=0.05, bone=("leg_back.L", "leg_back.R"), mirror=True)
paw = [(0.55, -2.12), (0.59, -2.51), (1.03, -2.66), (1.47, -2.51), (1.52, -2.12), (1.42, -1.37), (1.42, -1.06),
       (0.64, -1.06), (0.64, -1.37)]
claws = [(0.62, -2.35), (0.74, -2.92), (0.88, -2.5), (1.03, -3.0), (1.18, -2.5), (1.32, -2.92), (1.44, -2.35)]
for dy, name in ((0, "foot_front"), (3.15, "foot_back")):
    bones = (f"{name}.L", f"{name}.R")
    m.profile([(x, y + dy) for x, y in paw], 0.4, (0, 0, 0.2), PAW, plane="xy", chamfer=0.05, bone=bones,
              skip=("-z",), mirror=True)
    m.profile([(x, y + dy) for x, y in claws], 0.2, (0, 0, 0.12), CLAW, plane="xy", bone=bones, studs=False,
              mirror=True)

# tail: four tapering segments sharing edges, ending in a dark spade
low = [(2.0, 2.9), (3.2, 2.6), (4.4, 2.2), (5.5, 1.95), (6.4, 1.95)]
up = [(2.0, 3.75), (3.2, 3.35), (4.4, 2.85), (5.5, 2.45), (6.4, 2.3)]
for i, w in enumerate((0.95, 0.8, 0.65, 0.5)):
    m.profile([low[i], low[i + 1], up[i + 1], up[i]], w, (0, 0, 0), RED, bone="tail")
m.profile([(6.2, 2.12), (6.9, 2.75), (7.8, 2.1), (6.9, 1.5)], 0.3, (0, 0, 0), SPIKE, chamfer=0.04, bone="tail",
          studs=False)

# back spikes: triangles standing on the dorsal line from neck to tail, leaning back
spine = [(-2.6, 6.3), (-1.1, 4.0), (-1.0, 3.875), (2.0, 3.875), (2.0, 3.75), (3.2, 3.35), (4.4, 2.85), (5.5, 2.45)]


def top_z(y):
    for (y0, z0), (y1, z1) in zip(spine, spine[1:]):
        if y0 <= y <= y1:
            return z0 + (z1 - z0) * (y - y0) / ((y1 - y0) or 1)
    return spine[-1][1]


for y, h, bone in ((-2.15, 0.55, "head"), (-1.55, 0.65, "body"), (-0.45, 0.75, "body"), (0.65, 0.75, "body"),
                   (1.7, 0.65, "body"), (2.75, 0.55, "tail"), (3.85, 0.45, "tail"), (4.85, 0.35, "tail")):
    half = 0.38 if y > -1 else 0.3
    a, b = y - half, y + half
    m.profile([(a, top_z(a) - 0.15), (b, top_z(b) - 0.15), (y + half * 0.6, top_z(y) + h)], 0.3, (0, 0, 0), SPIKE,
              bone=bone, studs=False)


# wings: gold membrane with a scalloped trailing edge, dark arm along the top and two finger bones,
# drawn in the front view and swept back 25 degrees
def strip(p0, p1, w):
    (x0, z0), (x1, z1) = p0, p1
    dx, dz = x1 - x0, z1 - z0
    n = (dx * dx + dz * dz) ** 0.5
    ox, oz = -dz / n * w / 2, dx / n * w / 2
    return [(x0 + ox, z0 + oz), (x1 + ox, z1 + oz), (x1 - ox, z1 - oz), (x0 - ox, z0 - oz)]


WPOS, WROT = (0, -0.6, 0), (0, 0, 40)
m.profile([(0.9, 3.45), (0.9, 3.9), (2.9, 6.3), (5.3, 5.8), (4.8, 4.6), (4.1, 5.0), (3.6, 4.0), (2.9, 4.5),
           (2.2, 3.5)], 0.14, WPOS, WING, plane="xz", rot=WROT, mirror=True)
m.profile([(0.85, 3.65), (0.85, 4.15), (2.95, 6.65), (5.55, 6.0), (5.35, 5.65), (2.85, 6.2)], 0.32, WPOS, ARM,
          plane="xz", rot=WROT, mirror=True)
for tip in ((3.6, 4.0), (4.8, 4.6)):
    m.profile(strip((2.95, 6.3), tip, 0.22), 0.26, WPOS, ARM, plane="xz", rot=WROT, studs=False, mirror=True)

obj, maps = finish(m)
