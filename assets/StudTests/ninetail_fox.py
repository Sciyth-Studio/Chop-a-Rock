"""Nine-tailed fox in purple, no reference used: the cat's pack-quality body, head, haunches and paws, made a
fox with a tapered cream snout, cream cheeks and chest, tall dark-tipped ears, dark socks and a magenta
forehead mark, and nine brushy pale-tipped tails fanned behind like a peacock's, all on the tail bone."""
import os, sys
sys.path.insert(0, os.environ.get("STUD_KIT") or os.path.expanduser("~/.claude/skills/riptides-stud-builder/kit"))
import studkit as K
import parts
from run import finish

FUR, FUR_DK, CREAM, SOCK = K.rgb("8a44d0"), K.rgb("6c2fb0"), K.rgb("f4eaff"), K.rgb("3b1f5c")
EAR_IN, MARK, NOSE = K.rgb("e58ad8"), K.rgb("ff4fc4"), K.rgb("1a1919")

K.new_scene()
m = K.Model("NineTailFox", edge_paint=True)
m.bone("root", (0, 0, 0), (0, 0, 1))
m.bone("body", (0, 1.0, 2.85), (0, -1.0, 2.85), "root")
m.bone("head", (0, -2.0, 4.0), (0, -3.6, 4.6), "body")
m.bone("tail", (0, 1.8, 3.5), (0, 2.6, 5.0), "body")
for side, x in (("L", 1.06), ("R", -1.06)):
    m.bone(f"leg_front.{side}", (x, -1.3, 3.0), (x, -1.8, 0.3), "root")
    m.bone(f"leg_back.{side}", (x, 1.3, 3.0), (x, 0.9, 0.3), "root")
for leg in ("leg_front.L", "leg_front.R", "leg_back.L", "leg_back.R"):
    x, y, z = m.bones[leg][1]
    m.bone(leg.replace("leg", "foot"), (x, y, z), (x, y - 0.6, z), leg)

# body: the cat's outline, a cream chest on the front
body = [(2.01, 1.75), (2.01, 3.85), (0.3, 3.72), (-1.4, 4.01), (-2.51, 4.01), (-2.51, 2.95), (-1.8, 1.69)]
m.profile(body, 2.2, (0, 0, 0), FUR, chamfer=0.14, colors={"-y": CREAM})

# head: front outline with cream cheeks and lower face, a magenta mark between the eyes
cheek = [(0, 0), (0.6, 0), (0.35, 0.42), (0, 0.48)]
mark = [(0.5, 0.8), (0.57, 0.89), (0.5, 0.99), (0.43, 0.89)]
m.profile([(1.35, 3.15), (1.21, 5.42), (-1.21, 5.42), (-1.35, 3.15)], 2.25, (0, -2.54, 0), FUR, plane="xz",
          chamfer=0.05, bone="head", paint={
              "+x": [(CREAM, cheek)], "-x": [(CREAM, [(1 - u, v) for u, v in cheek])],
              "-y": [(CREAM, [(0, 0), (1, 0), (1, 0.4), (0.68, 0.46), (0.32, 0.46), (0, 0.4)]), (MARK, mark)]})
parts.eyes(m, -3.665, 4.78, gap=0.5, size=(0.64, 0.7), brow=0.12)
# snout: a cream wedge tapering forward, black nose on the tip
m.box((1.25, 1.35, 0.95), (0, -4.3, 3.72), CREAM, rot=(0, 0, 180), axis="y", taper=(0.45, 0.6), bone="head",
      skip=("-y",))
m.box((0.42, 0.28, 0.3), (0, -4.98, 3.86), NOSE, bone="head", studs=False)
# ears: tall triangles, pink inside, dark tips
m.profile([(0.1, 5.3), (0.7, 7.1), (1.25, 5.3)], 0.38, (0, -2.52, 0), FUR, plane="xz",
          paint={"-y": [(EAR_IN, [(0.18, 0.05), (0.5, 0.6), (0.82, 0.05)])]}, bone="head", studs=False, mirror=True)
m.profile([(0.5, 6.5), (0.7, 7.1), (0.88, 6.5)], 0.44, (0, -2.52, 0), SOCK, plane="xz", bone="head", studs=False,
          mirror=True)

# legs: the cat's, with dark socks painted round the bottom third; dark paws
sock = [(SOCK, [(0, 0), (1, 0), (1, 0.36), (0, 0.36)])]
socks = {"+x": sock, "-x": sock, "-y": sock, "+y": sock}
front = [(-1.04, 0.3), (-0.81, 3.1), (-1.06, 3.34), (-1.54, 3.34), (-1.85, 2.98), (-1.74, 0.3)]
m.profile(front, 0.65, (1.06, 0, 0), FUR, paint=socks, bone=("leg_front.L", "leg_front.R"), mirror=True)
haunch = [(0.6, 1.95), (0.6, 3.3), (1.3, 3.64), (2.03, 3.35), (2.03, 2.3), (1.75, 1.85), (1.05, 1.72)]
m.profile(haunch, 1.01, (1.03, 0, 0), FUR, chamfer=0.08, bone=("leg_back.L", "leg_back.R"), mirror=True)
m.profile([(0.8, 2.3), (1.85, 2.3), (1.61, 0.3), (0.93, 0.3)], 0.65, (1.03, 0, 0), FUR, paint=socks,
          bone=("leg_back.L", "leg_back.R"), mirror=True)
for y in (0.0, 2.71):
    paw = [(0.55, -2.06 + y), (0.59, -2.46 + y), (1.03, -2.6 + y), (1.47, -2.46 + y), (1.52, -2.06 + y),
           (1.42, -1.32 + y), (1.42, -1.01 + y), (0.64, -1.01 + y), (0.64, -1.32 + y)]
    m.profile(paw, 0.4, (0, 0, 0.2), SOCK, plane="xy", bone=("foot_front.L", "foot_front.R") if y == 0 else
              ("foot_back.L", "foot_back.R"), skip=("-z",), mirror=True)

# nine tails: a brush drawn rising up and back from the rump, fanned about the Y axis, the middle one
# tallest; each has a pale tip piece, and every other tail takes the darker purple so they read apart
brush = [(-0.2, 0.0), (-0.3, 1.0), (-0.2, 2.2), (0.15, 3.6), (1.15, 3.55), (1.25, 2.0), (0.85, 0.8), (0.2, -0.1)]
tip = [(0.1, 3.45), (1.2, 3.4), (1.05, 4.0), (0.7, 4.5), (0.3, 4.05)]
for i in range(9):
    ang, lean = -64 + 16 * i, (-8 if i % 2 == 0 else -42)
    k = 1.15 - 0.15 * abs(ang) / 64
    sc = lambda pts: [(y * k, z * k) for y, z in pts]
    col = FUR if i % 2 == 0 else FUR_DK
    pos = (0, 1.85, 3.45)
    m.profile(sc(brush), 0.8, pos, col, rot=(lean, ang, 0), bone="tail")
    m.profile(sc(tip), 0.84, pos, CREAM, rot=(lean, ang, 0), bone="tail")

obj, maps = finish(m)
