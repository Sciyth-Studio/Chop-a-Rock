"""Fox in the Bloky style, built with riptides-stud-builder as a test, measured off assets/Pets/Fox/Fox_sheet.webp.

Bloky's chamfered cube is head and body. Built at 2x game size (cube 4 x 3.8 x 3.8) so the kit's
0.75 stud grid lands about five studs a face; scale by 0.5 on import to match the Studio Fox.
Sheet measurements (front view, body 345 px = 4 studs): eyes 1.2 across at x +-0.85, eye centre
55% up the body, snout 1.4 x 0.75 just under the eyes, chest band 2.8 wide across the bottom front,
ears 1.4 wide and 1.5 tall near the front corners, feet 1.1 x 0.5, body 0.4 off the ground,
tail as tall as the body plus 0.8, behind and a little to the Fox's right.
"""
import os, sys
sys.path.insert(0, os.environ.get("STUD_KIT") or os.path.expanduser("~/.claude/skills/riptides-stud-builder/kit"))
import studkit as K
from run import finish

ORANGE = K.rgb("ff730f")
WHITE = K.rgb("f5f5f5")
BLACK = K.rgb("191919")

W, D, H = 4.0, 3.8, 3.8
LIFT = 0.42
Z0, Z1 = LIFT, LIFT + H
FRONT = -D / 2

K.new_scene()
m = K.Model("FoxCube")
m.bone("root", (0, 0, 0), (0, 0, 1))
m.bone("body", (0, 0.6, 1.6), (0, -0.6, 1.6), "root")
m.bone("head", (0, -0.4, Z1 - 0.6), (0, -1.6, Z1 - 0.6), "body")   # kept for the shipped clips; nothing rides it, the cube is head and body
m.bone("tail", (0, 1.9, 1.4), (0, 3.0, 4.6), "body")
for side, x in (("L", 1.0), ("R", -1.0)):
    for y, leg in ((-1.1, "front"), (1.0, "back")):
        m.bone(f"leg_{leg}.{side}", (x, y, LIFT + 0.3), (x, y, 0.08), "root")
        m.bone(f"foot_{leg}.{side}", (x, y, 0.08), (x, y - 0.5, 0.08), f"leg_{leg}.{side}")

# body: Bloky's cube with broad single-segment chamfers
m.box((W, D, H), (0, 0, (Z0 + Z1) / 2), ORANGE, chamfer=0.4)

# chest band: white across the bottom front, wrapping the lower edge
m.box((2.8, 0.95, 0.85), (0, FRONT + 0.43, LIFT + 0.4), WHITE, chamfer=0.32)

# eyes: Bloky's chamfered squares, big as on the sheet (white plate, black pupil, glint upper right)
EX, EZ = 0.86, 2.5
m.prism(8, 0.65, 0.14, (EX, FRONT - 0.03, EZ), WHITE, axis="y", studs=False, skip=("+y",), mirror=True)
m.prism(8, 0.49, 0.1, (EX, FRONT - 0.11, EZ), BLACK, axis="y", studs=False, skip=("+y",), mirror=True)
m.box((0.24, 0.06, 0.24), (EX + 0.16, FRONT - 0.17, EZ + 0.17), WHITE, studs=False, skip=("+y",), mirror=True)

# snout: white block just under the eyes, black nose on its upper front
m.box((1.4, 0.5, 0.75), (0, FRONT - 0.1, 1.45), WHITE, chamfer=0.1, skip=("+y",))
m.box((0.46, 0.08, 0.28), (0, FRONT - 0.37, 1.6), BLACK, studs=False, skip=("+y",))

# ears: broad orange pyramids near the front corners, black tips, white inner triangle
EB = Z1 - 0.4
base = [(0.45, -1.4, EB), (1.85, -1.4, EB), (1.85, -0.5, EB), (0.45, -0.5, EB)]
mid = [(0.935, -1.15, Z1 + 0.85), (1.565, -1.15, Z1 + 0.85), (1.565, -0.75, Z1 + 0.85), (0.935, -0.75, Z1 + 0.85)]
m.hull(base + mid, ORANGE, bone="body", mirror=True)
tip = [(0.9, -1.18, Z1 + 0.8), (1.6, -1.18, Z1 + 0.8), (1.6, -0.72, Z1 + 0.8), (0.9, -0.72, Z1 + 0.8), (1.3, -0.95, Z1 + 1.5)]
m.hull(tip, BLACK, bone="body", studs=False, mirror=True)
inner = [(0.75, -1.36, Z1 + 0.05), (1.75, -1.36, Z1 + 0.05), (1.25, -1.19, Z1 + 0.72)]
m.hull(inner + [(x, y + 0.08, z) for x, y, z in inner], WHITE, bone="body", studs=False, mirror=True)

# feet: four stubby black blocks under the corners
for y, leg in ((-1.1, "front"), (1.0, "back")):
    m.box((1.1, 1.0, 0.55), (1.0, y, 0.275), BLACK, chamfer=0.06, bone=(f"foot_{leg}.L", f"foot_{leg}.R"),
          skip=("+z",), mirror=True)

# tail: fat side outline rising from the low back past the top of the body, white tip, centred on the back
TX = 0.0
m.profile([(1.6, 0.95), (2.7, 0.8), (3.5, 1.4), (3.95, 2.5), (3.9, 3.6), (2.6, 3.6), (2.2, 2.9), (1.6, 2.5)],
          1.5, (TX, 0, 0), ORANGE, chamfer=0.25, bone="tail")
m.profile([(2.45, 3.4), (3.95, 3.4), (4.0, 4.3), (3.6, 5.0), (3.0, 5.15), (2.5, 4.7)],
          1.4, (TX, 0, 0), WHITE, chamfer=0.25, bone="tail")

obj, maps = finish(m)
