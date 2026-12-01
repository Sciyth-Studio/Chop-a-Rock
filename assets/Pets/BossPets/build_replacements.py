import bpy, bmesh, math, sys
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

sys.path.insert(0, r"C:\Users\Admin\Documents\RobloxDev\.claude\skills\rock-model\scripts")
import rock_builder as rb

V = Vector
X = {"Pufferfish": 13.0, "WoollyMammoth": 16.5, "Anaconda": 20.5}
ONLY = globals().get("ONLY")


def col(name):
    c = bpy.data.collections.get(name)
    if c is None:
        c = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(c)
    for o in list(c.objects):
        me = o.data
        bpy.data.objects.remove(o)
        if me.users == 0:
            bpy.data.meshes.remove(me)
    return c


def put(pet, name, me, rgb, uv=True, neon=False):
    me.name = name
    if uv:
        rb.planar_stud_uvs(me)
    me.materials.clear()
    me.materials.append(rb.plain_material(f"Pet_{name}_Mat", rgb))
    if neon:
        me["neon"] = True
    for p in me.polygons:
        p.use_smooth = False
    o = bpy.data.objects.new(name, me)
    bpy.data.collections[pet].objects.link(o)
    o.location.x = X[pet]
    return o


def copy(src, off=(0, 0, 0), scale=None, pivot=(0, 0, 0)):
    me = bpy.data.meshes["SRC_" + src].copy()
    if scale:
        me.transform(Matrix.Translation(V(pivot)) @ Matrix.Diagonal((*scale, 1)) @ Matrix.Translation(-V(pivot)))
    me.transform(Matrix.Translation(V(off)))
    return me


def hulls(groups):
    bm = bmesh.new()
    for g in groups:
        rb.hull_into(bm, [V(p) for p in g])
    me = bpy.data.meshes.new("_h")
    bm.to_mesh(me)
    bm.free()
    return me


def ring(c, d, r, n=6, rot=0.0, squash=1.0):
    c, d = V(c), V(d).normalized()
    ref = V((0, 0, 1)) if abs(d.z) < 0.9 else V((0, 1, 0))
    u = d.cross(ref).normalized()
    v = d.cross(u).normalized()
    return [c + (u * math.cos(rot + i * math.tau / n) + v * math.sin(rot + i * math.tau / n) * squash) * r for i in range(n)]


def cone(base, tip, r, n=4, rot=0.0):
    return ring(base, V(tip) - V(base), r, n, rot) + [V(tip)]


def crystal(base, tip, r, n=5, rot=0.0):
    base, tip = V(base), V(tip)
    d = tip - base
    return ring(base, d, r * 0.7, n, rot) + ring(base + d * 0.5, d, r, n, rot) + [tip]


def cbox(c, size, ch=0.05):
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    pts = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                pts += [V((c[0] + sx * (hx - ch), c[1] + sy * hy, c[2] + sz * hz)), V((c[0] + sx * hx, c[1] + sy * (hy - ch), c[2] + sz * hz)), V((c[0] + sx * hx, c[1] + sy * hy, c[2] + sz * (hz - ch)))]
    return pts


def mx(groups):
    return groups + [[V((-p[0], p[1], p[2])) for p in g] for g in groups]


def band(src, z0, z1, grow):
    bm = bmesh.new()
    bm.from_mesh(bpy.data.meshes["SRC_" + src])
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    r = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, z1), plane_no=(0, 0, 1), clear_outer=True)
    edges = [e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
    if edges:
        bmesh.ops.holes_fill(bm, edges=edges)
    for v in bm.verts:
        v.co.x *= grow
        v.co.y *= grow
        if v.co.z < z0 + 0.001:
            v.co.z = z0
    me = bpy.data.meshes.new("_b")
    bm.to_mesh(me)
    bm.free()
    return me


def mouth_ring(c, ro, ri, depth, n=8):
    bm = bmesh.new()
    c = V(c)
    rows = []
    for y, r in ((0, ro), (0, ri), (depth, ri), (depth, ro)):
        rows.append([bm.verts.new(c + V((math.cos(i * math.tau / n + math.pi / n) * r, y, math.sin(i * math.tau / n + math.pi / n) * r))) for i in range(n)])
    for a, b in ((0, 1), (1, 2), (2, 3), (3, 0)):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((rows[a][i], rows[a][j], rows[b][j], rows[b][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new("_m")
    bm.to_mesh(me)
    bm.free()
    return me


def build_pufferfish():
    P = "Pufferfish"
    col(P)
    put(P, P, copy("Clownfish"), (255, 200, 30))
    put(P, P + "_Belly", band("Clownfish", 0.0, 0.3, 1.012), (250, 232, 170))
    put(P, P + "_Eyes", copy("Clownfish_Eyes", (0, 0, 0.04)), (245, 245, 245), uv=False)
    put(P, P + "_Pupils", copy("Clownfish_Pupils", (0, 0, 0.04)), (20, 20, 20), uv=False)
    put(P, P + "_Mouth", mouth_ring((0, -0.535, 0.27), 0.085, 0.035, 0.07), (255, 228, 110), uv=False)
    tree = BVHTree.FromObject(bpy.data.objects[P], bpy.context.evaluated_depsgraph_get())
    off = V((0, 0, 0))

    def inside(q):
        loc, nrm, _, _ = tree.find_nearest(q + off)
        return loc is not None and (q + off - loc).dot(nrm) < 0

    def seated(p, n, h, r):
        p, n = V(p), V(n).normalized()
        hit, _, _, _ = tree.ray_cast(p + n * 2.0 + off, -n)
        s = hit - off if hit is not None else p
        depth = 0.02
        while depth < 0.3 and not all(inside(q) for q in ring(s - n * depth, n, r)):
            depth += 0.02
        return ring(s - n * depth, n, r) + [s + n * h]

    spikes = []
    for x, y, h in ((0, -0.1, 0.2), (0.27, -0.24, 0.16), (-0.27, -0.24, 0.16), (0.27, 0.24, 0.16), (-0.27, 0.24, 0.16)):
        spikes.append(seated((x, y, 0.5), (0, 0, 1), h, 0.1))
    for s in (1, -1):
        for y, z in ((-0.22, 0.72), (0.28, 0.7), (0.3, 0.4)):
            spikes.append(seated((0, y, z), (s, 0, 0), 0.15, 0.09))
    for x, z in ((0.26, 0.72), (-0.26, 0.72), (0.27, 0.42), (-0.27, 0.42)):
        spikes.append(seated((x, 0, z), (0, 1, 0), 0.15, 0.09))
    put(P, P + "_Spikes", hulls(spikes), (250, 232, 180))
    fins = mx([[(0.48, -0.05, 0.32), (0.48, 0.22, 0.34), (0.48, -0.02, 0.58), (0.48, 0.18, 0.56), (0.66, 0.1, 0.36), (0.66, 0.28, 0.4), (0.66, 0.12, 0.62), (0.66, 0.26, 0.6), (0.52, 0.1, 0.45)]])
    fins.append([(0.07, 0.45, 0.4), (-0.07, 0.45, 0.4), (0.07, 0.45, 0.62), (-0.07, 0.45, 0.62), (0.045, 0.74, 0.26), (-0.045, 0.74, 0.26), (0.045, 0.74, 0.82), (-0.045, 0.74, 0.82)])
    put(P, P + "_Fins", hulls(fins), (255, 140, 30))


def build_mammoth():
    P = "WoollyMammoth"
    col(P)
    put(P, P, copy("Elephant.001"), (205, 105, 50))
    put(P, P + "_Eyes", copy("Elephant_Eyes.001"), (245, 245, 245), uv=False)
    put(P, P + "_Pupils", copy("Elephant_Pupils.001"), (20, 20, 20), uv=False)
    put(P, P + "_Trunk", copy("Elephant_Trunk.001", scale=(1.5, 1.25, 1.0), pivot=(0, -0.45, 0.3)), (195, 98, 46))
    put(P, P + "_Feet", copy("Elephant_Feet.001", scale=(1.05, 1.05, 1.0)), (195, 98, 46))
    put(P, P + "_Nails", copy("Elephant_Nails.001", scale=(1.05, 1.05, 1.0)), (245, 225, 190))
    put(P, P + "_Tail", copy("Elephant_Tail.001", scale=(2.0, 1.0, 2.0), pivot=(0, 0.5, 0.56)), (195, 98, 46))
    put(P, P + "_Tuft", copy("Elephant_Tuft.001", scale=(2.4, 1.4, 1.6), pivot=(0, 0.64, 0.42)), (120, 58, 36))
    ears = mx([cbox((0.58, 0.04, 0.66), (0.16, 0.44, 0.46), 0.12)])
    put(P, P + "_Ears", hulls(ears), (180, 88, 44))
    fur = []
    w, d = 0.535, 0.515
    fur.append(cbox((0, 0, 0.29), (w * 2, d * 2, 0.36), 0.07))
    for i in range(7):
        t = -0.42 + i * 0.14
        h = 0.2 if i % 2 == 0 else 0.13
        for s in (1, -1):
            fur.append([V((s * w, t - 0.07, 0.45)), V((s * w, t + 0.07, 0.45)), V((s * (w - 0.05), t - 0.07, 0.45)), V((s * (w - 0.05), t + 0.07, 0.45)), V((s * (w - 0.02), t, 0.45 + h))])
            fur.append([V((t - 0.07, s * d, 0.45)), V((t + 0.07, s * d, 0.45)), V((t - 0.07, s * (d - 0.05), 0.45)), V((t + 0.07, s * (d - 0.05), 0.45)), V((t, s * (d - 0.02), 0.45 + h))])
    put(P, P + "_Fur", hulls(fur), (125, 60, 38))
    tusk = [(0.22, -0.3, 0.44), (0.27, -0.47, 0.38), (0.37, -0.66, 0.2), (0.58, -0.76, 0.25), (0.69, -0.7, 0.5)]
    rad = (0.14, 0.14, 0.135, 0.12, 0.1)
    groups = []
    for i in range(len(tusk) - 1):
        a, b = V(tusk[i]), V(tusk[i + 1])
        groups.append(ring(a, b - a, rad[i]) + ring(b, b - a, rad[i + 1]))
    put(P, P + "_Tusks", hulls(mx(groups)), (245, 225, 180))
    ice = mx([crystal((0.69, -0.7, 0.46), (0.72, -0.68, 0.78), 0.13)])
    ice += [crystal((0, -0.05, 0.98), (0, -0.05, 1.3), 0.13), crystal((0.22, 0.08, 0.98), (0.25, 0.08, 1.17), 0.085, rot=0.5), crystal((-0.22, 0.08, 0.98), (-0.25, 0.08, 1.17), 0.085, rot=1.0)]
    put(P, P + "_Ice", hulls(ice), (120, 220, 255), neon=True)


def path_points(ctrl, n):
    pts = []
    c = [V(p) for p in ctrl]
    c = [c[0]] + c + [c[-1]]
    for i in range(1, len(c) - 2):
        p0, p1, p2, p3 = c[i - 1], c[i], c[i + 1], c[i + 2]
        for k in range(n):
            t = k / n
            pts.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    pts.append(c[-2])
    return pts


def build_anaconda():
    P = "Anaconda"
    col(P)
    hz, hy, SX, SY, SZ = 0.42, -0.5, 0.92, 1.45, 0.75
    yf = hy - 0.48 * SY
    put(P, P, copy("Clownfish", (0, hy, hz), scale=(SX, SY, SZ)), (140, 200, 40))
    eo = (0, hy - 0.48 * (SY - 1), hz - 0.065)
    put(P, P + "_Eyes", copy("Clownfish_Eyes", eo), (245, 245, 245), uv=False)
    put(P, P + "_Pupils", copy("Clownfish_Pupils", eo), (20, 20, 20), uv=False)
    R, cy, z = 0.74, 0.22, 0.36
    ctrl = [(0, -0.2, 0.78), (0, 0.3, 0.74), (0, 0.78, 0.52)]
    for a in range(0, 360 + 1, 30):
        r = math.radians(90 + a)
        ctrl.append((math.cos(r) * R, cy + math.sin(r) * R, z))
    ctrl = ctrl[:3] + ctrl[4:-1]
    pts = path_points(ctrl, 4)
    nn = len(pts)
    radii = []
    for i in range(nn):
        t = i / (nn - 1)
        radii.append(0.4 if t < 0.82 else 0.4 - (t - 0.82) / 0.18 * 0.34)
    bm = bmesh.new()
    rings = []
    sides = 8
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, nn - 1)] - pts[max(i - 1, 0)]).normalized()
        side = d.cross(V((0, 0, 1))).normalized()
        up = side.cross(d).normalized()
        rings.append([bm.verts.new(p + (side * math.cos(k * math.tau / sides + math.pi / sides) + up * math.sin(k * math.tau / sides + math.pi / sides) * 0.9) * radii[i]) for k in range(sides)])
    for i in range(nn - 1):
        for k in range(sides):
            j = (k + 1) % sides
            bm.faces.new((rings[i][k], rings[i][j], rings[i + 1][j], rings[i + 1][k]))
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    for v in bm.verts:
        v.co.z = max(v.co.z, 0.0)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.normal_update()
    bm.faces.index_update()
    belly_faces = [f for f in bm.faces if f.normal.z < -0.35 or f.calc_center_median().z < 0.06]
    keep = {f.index for f in belly_faces}
    bb = bm.copy()
    bmesh.ops.delete(bm, geom=belly_faces, context="FACES")
    bb.faces.index_update()
    bmesh.ops.delete(bb, geom=[f for f in bb.faces if f.index not in keep], context="FACES")
    for b, name, rgb in ((bm, P + "_Coil", (140, 200, 40)), (bb, P + "_Belly", (235, 195, 50))):
        me = bpy.data.meshes.new("_c")
        b.to_mesh(me)
        b.free()
        put(P, name, me, rgb)
    spots, glow = [], []
    for i in range(3, nn - 3, 3):
        p = pts[i]
        d = (pts[i + 1] - pts[i - 1]).normalized()
        side = d.cross(V((0, 0, 1))).normalized()
        up = side.cross(d).normalized()
        r = radii[i]
        for s in (1, -1):
            if (i // 3) % 2 == (0 if s > 0 else 1):
                f0 = 0.55 if s > 0 else math.pi - 0.55
                pts_s = []
                for k in range(7):
                    th = k * math.tau / 7
                    f, t = f0 + math.cos(th) * 0.5, math.sin(th) * 0.24
                    for lift in (1.03, 0.85):
                        pts_s.append(p + d * t + (side * math.cos(f) + up * math.sin(f) * 0.9) * r * lift)
                pts_s.append(p + (side * math.cos(f0) + up * math.sin(f0) * 0.9) * r * 1.035)
                spots.append(pts_s)
        if radii[i] > 0.2:
            top = p + up * r * 0.88
            glow.append(ring(top - up * 0.04, up, 0.13, n=4, rot=math.pi / 4, squash=0.8) + [top + up * 0.1 + d * 0.03])
    put(P, P + "_Spots", hulls(spots), (88, 72, 38))
    put(P, P + "_Glow", hulls(glow), (220, 255, 60), neon=True)
    tongue = [cbox((0, yf - 0.04, hz + 0.1), (0.1, 0.26, 0.04), 0.015)]
    tongue += mx([[(0.0, yf - 0.15, hz + 0.12), (0.05, yf - 0.15, hz + 0.12), (0.0, yf - 0.15, hz + 0.08), (0.05, yf - 0.15, hz + 0.08), (0.12, yf - 0.3, hz + 0.0), (0.09, yf - 0.3, hz - 0.03)]])
    put(P, P + "_Tongue", hulls(tongue), (240, 60, 40))


builders = {"Pufferfish": build_pufferfish, "WoollyMammoth": build_mammoth, "Anaconda": build_anaconda}
for k, fn in builders.items():
    if ONLY is None or k in ONLY:
        fn()
tri_report = {}
for k in builders:
    c = bpy.data.collections.get(k)
    if c:
        t = 0
        for o in c.objects:
            o.data.calc_loop_triangles()
            t += len(o.data.loop_triangles)
        tri_report[k] = t
