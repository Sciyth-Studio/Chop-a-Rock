import bpy, sys
from mathutils import Vector

sys.path.insert(0, r"C:\Users\Admin\Documents\RobloxDev\.claude\skills\rock-model\scripts")
import rock_builder as rb

ROOT = r"C:\Users\Admin\Documents\RobloxDev\assets\Pets\BossPets"


def render(path, target, direction, scale, res=(1200, 500)):
    scene = bpy.context.scene
    rb.setup_preview_scene()
    scene.render.engine = "BLENDER_EEVEE"
    cam = scene.camera
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = scale
    cam.data.clip_end = 500
    cam.location = Vector(target) + Vector(direction).normalized() * 80
    cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


OFFSET = {"BigCroc": -8.0, "BoulderCrab": 0.0, "FrostYeti": 8.0, "Pufferfish": 13.0, "WoollyMammoth": 16.5, "Anaconda": 20.5}
SIX = [("front", (0, -1, 0.0)), ("back", (0, 1, 0.0)), ("left", (1, 0, 0.0)), ("right", (-1, 0, 0.0)), ("top", (0, -0.001, 1)), ("34", (-0.8, -1, 0.5))]


def grid(name, z=2.2, scale=None, cell=(420, 300)):
    objs = [o for o in bpy.data.objects if o.type == "MESH" and o.users_collection and o.users_collection[0].name in OFFSET]
    for o in objs:
        o.hide_render = o.users_collection[0].name != name
    col = bpy.data.collections[name].objects
    ext = max(max(abs((o.matrix_world @ v.co)[i] - (OFFSET[name] if i == 0 else 0)) for o in col for v in o.data.vertices) for i in (0, 1))
    scale = scale or ext * 2.6
    imgs = []
    for tag, d in SIX:
        p = rf"{ROOT}\_g_{tag}.png"
        render(p, (OFFSET[name], 0, z), d, scale, cell)
        imgs.append(bpy.data.images.load(p))
    for o in objs:
        o.hide_render = False
    w, h = cell
    out = bpy.data.images.new("_grid", w * 3, h * 2)
    import numpy as np
    buf = np.zeros((h * 2, w * 3, 4), dtype=np.float32)
    for i, im in enumerate(imgs):
        a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)
        r, c = 1 - i // 3, i % 3
        buf[r * h:(r + 1) * h, c * w:(c + 1) * w] = a
        bpy.data.images.remove(im)
    out.pixels = buf.ravel()
    path = rf"{ROOT}\{name}_views.png"
    out.filepath_raw = path
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)
    return path


def sheet(tag, views, target=(0, 0, 2.2), scale=27, res=(1200, 450)):
    paths = []
    for name, d in views:
        p = rf"{ROOT}\_{tag}_{name}.png"
        render(p, target, d, scale, res)
        paths.append(p)
    imgs = [bpy.data.images.load(p) for p in paths]
    w, h = imgs[0].size
    out = bpy.data.images.new(f"_{tag}", w, h * len(imgs))
    px = []
    for im in reversed(imgs):
        px.extend(im.pixels[:])
    out.pixels = px
    out.filepath_raw = rf"{ROOT}\{tag}.png"
    out.file_format = "PNG"
    out.save()
    for im in imgs:
        bpy.data.images.remove(im)
    bpy.data.images.remove(out)
    return rf"{ROOT}\{tag}.png"
