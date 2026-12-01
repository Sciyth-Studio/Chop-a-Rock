import bpy, math

SRC = r"C:\Users\Admin\Documents\RobloxDev\assets\Bosses\build_bosses.py"
_lib = open(SRC, encoding="utf-8").read().split("def build_croc")[0]
exec(_lib, globals())

OFFSET = {"BigCroc": -8.0, "BoulderCrab": 0.0, "FrostYeti": 8.0}
ONLY = globals().get("ONLY")
for _m in ("Bloky_Eyes", "Bloky_Pupils"):
    bpy.data.meshes[_m].use_fake_user = True


def pet_finish(b):
    tris = b.finish()
    for obj in list(b.col.objects):
        if obj.name == f"{b.name}_Body":
            obj.name = b.name
            obj.data.name = b.name
    return tris


def build_croc():
    GREEN, GREEN2, DARK, LIME, TOOTH, NOSE = (52, 150, 58), (44, 134, 52), (30, 104, 44), (200, 235, 80), (245, 245, 240), (28, 92, 38)
    b = Boss("BigCroc")
    p = b.piece("Body", (0, 0, 1.5), "Root", sym=True)
    p.ball((0, -1.6, 2.2), (2.1, 1.8, 1.6), GREEN, e=2.8)
    p.ball((0, 0.6, 1.95), (2.0, 1.9, 1.4), GREEN, e=2.6)
    p.ball((0, -2.0, 1.15), (2.25, 1.55, 0.75), LIME, e=3.0)
    p.tube([(0, 2.0, 1.8), (0, 3.3, 1.3), (0, 4.7, 0.65)], [1.35, 0.95, 0.28], GREEN, n=10, squash=0.75)
    p.paint(lambda q, n: q.y > 1.8 and q.z < 0.55 + max(0.0, 4.7 - q.y) * 0.12 and n.z < 0.2, LIME)
    for x, y in ((1.65, -1.0), (1.6, 1.5)):
        p.ball((x, y, 0.5), (0.75, 0.85, 0.55), GREEN2, both=True, e=3.2)
        for dx in (-0.36, 0.0, 0.36):
            p.ball((x + dx, y - 0.85, 0.22), (0.18, 0.3, 0.22), DARK, both=True, e=3.0)
    for i, (y, z, h) in enumerate(((-1.9, 3.6, 0.65), (-0.75, 3.35, 0.95), (0.45, 3.3, 1.05), (1.6, 3.0, 0.95), (2.65, 2.55, 0.8), (3.6, 1.95, 0.6), (4.35, 1.35, 0.42))):
        p.detail(cone((0, y, z - 0.3), (0, y + 0.15, z + h * 0.85), 0.68 - i * 0.05, n=4, rot=math.pi / 4), DARK)
    for y, z, x in ((-0.6, 3.1, 1.15), (0.5, 3.05, 1.25), (1.6, 2.75, 1.15), (2.6, 2.3, 0.9)):
        p.detail(cone((x, y, z - 0.25), (x + 0.5, y + 0.12, z + 0.5), 0.45, n=4, rot=math.pi / 4), DARK, both=True)
    p.detail(cbox((0.5, -3.42, 2.05), (0.28, 0.12, 0.14), 0.03), NOSE, both=True)
    for a in (0.3, 0.68, 1.05, 1.4):
        x, y = 2.1 * math.sin(a), -2.0 - 1.48 * math.cos(a)
        h = 0.62 if a == 1.05 else 0.45
        p.detail(cone((x, y, 1.78), (x, y - 0.04, 1.78 + h), 0.2 if h < 0.5 else 0.26, n=4, rot=math.pi / 4), TOOTH, both=True)
    ey, ez, cx = -3.3, 2.65, 1.05
    for side in (1, -1):
        p.detail(brow_pts(cx, ey + 0.3, ey - 0.42, ez + 0.55, 0.6, side), DARK)
    b.eyes("Body", 4.6, cx, ey, ez)
    return pet_finish(b)


def build_yeti():
    FUR, NAVY, BROW, HORN, ICE = (158, 202, 244), (40, 72, 138), (26, 48, 98), (242, 238, 226), (90, 200, 255)
    b = Boss("FrostYeti")
    p = b.piece("Body", (0, 0, 2.5), "Root", sym=True)
    p.ball((0, 0, 2.75), (2.3, 2.0, 2.3), FUR, e=2.4)
    p.ball((0, 0.3, 4.1), (1.8, 1.5, 1.0), FUR, e=2.6)
    p.ball((1.5, 0.9, 3.6), (0.9, 0.9, 0.9), FUR, both=True, e=2.4)
    p.ball((0, 1.4, 2.3), (1.3, 0.8, 1.2), FUR, e=2.4)
    for g in scallops((0, 0, 1.25), 2.05, 1.8, 7, 0.8, 0.5, a0=-0.5, a1=math.pi + 0.5, seed=3):
        p.solid(g, FUR)
    face = ((1.6, -1.75, 3.9), (1.7, -1.85, 2.9), (1.2, -2.0, 1.95), (0.0, -2.1, 1.35), (0.0, -2.05, 3.7))
    p.solid([V((x * k, y + dy, z)) for k in (-1, 1) for x, y, z in face for dy in (0.0, 0.8)], NAVY)
    p.ball((0, -1.6, 4.05), (0.5, 0.4, 0.45), FUR, e=2.2)
    p.ball((2.2, -0.1, 2.7), (0.85, 0.95, 0.85), FUR, both=True, e=2.6)
    p.ball((2.5, -0.4, 1.45), (1.0, 1.05, 1.0), NAVY, both=True, e=2.6)
    p.ball((1.15, -0.35, 0.38), (0.75, 0.95, 0.4), NAVY, both=True, e=3.4)
    for dx in (-0.32, 0.0, 0.32):
        p.ball((1.15 + dx, -1.25, 0.25), (0.16, 0.3, 0.25), NAVY, both=True, e=3.0)
    ey, ez, cx = -2.05, 2.95, 0.72
    for side in (1, -1):
        p.detail(brow_pts(cx, ey + 0.25, ey - 0.34, ez + 0.42, 0.5, side), BROW)
        pts = [(side * x, y, z) for x, y, z in ((1.25, -0.1, 3.95), (1.6, -0.1, 4.55), (1.8, -0.15, 5.2), (1.7, -0.2, 5.8))]
        for g in chain(pts, (0.55, 0.46, 0.3, 0.0)):
            p.detail(g, HORN)
    p.detail(cone((1.0, -1.98, 1.65), (1.05, -2.12, 2.3), 0.27, n=4), HORN, both=True)
    p.detail(cbox((0, -2.1, 1.85), (1.3, 0.08, 0.06), 0.02), BROW)
    for i, (a, c, r) in enumerate((((2.0, 0.4, 3.6), (2.7, 0.5, 4.5), 0.5), ((1.7, 1.0, 3.9), (2.1, 1.5, 4.7), 0.4))):
        p.detail(crystal(a, c, r, rot=i), ICE, both=True)
    b.eyes("Body", 3.6, cx, ey, ez)
    return pet_finish(b)


def build_crab():
    RED, RED2, ROCK, ROCK2, MOSS, TAN = (238, 62, 46), (212, 50, 38), (142, 142, 142), (110, 110, 110), (145, 195, 55), (195, 165, 95)
    b = Boss("BoulderCrab")
    p = b.piece("Body", (0, 0, 1.0), "Root", sym=True)
    p.ball((0, 0.3, 1.0), (1.45, 1.45, 0.6), RED, e=2.8)
    p.ball((0, -1.1, 0.85), (1.0, 0.45, 0.4), TAN, e=3.0)
    for i, (y, yaw) in enumerate(((-0.4, -0.45), (0.45, 0.05), (1.3, 0.55))):
        d = V((math.cos(yaw), math.sin(yaw), 0))
        root = V((1.2, y, 1.1))
        knee = root + d * 1.0 + V((0, 0, 0.45))
        tip = knee + d * 0.55
        tip.z = 0.0
        p.tube([root, knee, tip], [0.45, 0.42, 0.18], RED if i % 2 == 0 else RED2, n=6, both=True)
    p.tube([(1.0, -0.9, 1.0), (1.6, -1.8, 1.0)], [0.45, 0.42], RED2, n=6, both=True)
    p.ball((1.6, -2.4, 1.0), (1.05, 1.0, 1.0), RED, both=True, e=2.6)
    p.tube([(1.35, -3.1, 1.4), (0.9, -3.5, 1.2), (0.5, -3.45, 0.8)], [0.52, 0.34, 0.1], RED, n=6, squash=0.8, both=True)
    p.tube([(1.5, -3.0, 0.45), (1.0, -3.3, 0.4), (0.65, -3.2, 0.45)], [0.38, 0.25, 0.08], RED2, n=6, squash=0.8, both=True)
    p.tube([(0.78, -1.3, 1.3), (0.78, -1.95, 1.75), (0.78, -2.25, 2.05)], [0.2, 0.2, 0.2], RED, n=6, both=True)

    s = b.piece("Shell", (0, 0.3, 1.5), "Body", sym=True, density=1.6)
    s.zmin = 0.85
    s.ball((0, 0.35, 2.35), (2.5, 2.45, 2.3), ROCK, sub=3, e=2.1)
    s.ball((-1.0, 0.8, 2.75), (1.7, 1.6, 1.6), ROCK, sub=3, e=2.2)
    s.ball((1.1, -0.1, 2.65), (1.6, 1.6, 1.55), ROCK, sub=3, e=2.2)
    s.plates(((0.55, -0.55, 0.7), (-0.6, -0.2, 0.8), (0.15, 0.8, 0.6), (-0.9, 0.45, 0.25), (0.95, 0.35, 0.3)), (0, 0.35, 2.45), 0.62, MOSS)
    ey, ez, cx = -2.35, 2.15, 0.78
    b.eyes("Shell", 3.8, cx, ey, ez)
    return pet_finish(b)


builders = {"BigCroc": build_croc, "FrostYeti": build_yeti, "BoulderCrab": build_crab}
tri_report = {name: fn() for name, fn in builders.items() if ONLY is None or name in ONLY}
