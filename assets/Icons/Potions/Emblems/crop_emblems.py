import bpy, sys, os
import numpy as np
src, out = sys.argv[sys.argv.index("--") + 1:][:2]
samples = {"Luck": [(150, 300)], "Strength": [(130, 300)], "Hatch": [(150, 330), (372, 330), (360, 400)], "Speed": [(230, 250)], "Focus": [(230, 285)]}
crops = {"Luck": (258, 318, 132), "Strength": (248, 318, 124), "Hatch": (265, 330, 118), "Speed": (248, 360, 95), "Focus": (258, 358, 94)}
for key, (cx, cy, half) in crops.items():
    im = bpy.data.images.load(os.path.join(src, f"Potion_{key}.png"))
    w, h = im.size
    a = np.array(im.pixels[:], np.float32).reshape(h, w, 4)[::-1]
    c = a[cy - half:cy + half, cx - half:cx + half].copy()
    n = c.shape[0]
    d = np.full(c.shape[:2], 9.0, np.float32)
    for lx, ly in samples[key]:
        liquid = np.median(a[ly - 4:ly + 5, lx - 4:lx + 5, :3].reshape(-1, 3), axis=0)
        d = np.minimum(d, np.linalg.norm(c[..., :3] - liquid, axis=2))
    keep = d > 0.3
    region = np.zeros_like(keep)
    region[n // 4:3 * n // 4, n // 2 - 3:n // 2 + 3] = True
    region &= keep
    if not region.any():
        region = keep.copy()
    for _ in range(n):
        grown = region.copy()
        grown[1:] |= region[:-1]; grown[:-1] |= region[1:]
        grown[:, 1:] |= region[:, :-1]; grown[:, :-1] |= region[:, 1:]
        grown &= keep
        if (grown == region).all():
            break
        region = grown
    filled = region.copy()
    outside = np.zeros_like(region)
    outside[0, :] = outside[-1, :] = outside[:, 0] = outside[:, -1] = True
    outside &= ~region
    for _ in range(n):
        g = outside.copy()
        g[1:] |= outside[:-1]; g[:-1] |= outside[1:]
        g[:, 1:] |= outside[:, :-1]; g[:, :-1] |= outside[:, 1:]
        g &= ~region
        if (g == outside).all():
            break
        outside = g
    filled = ~outside
    soft = np.clip((d - 0.2) / 0.15, 0, 1)
    alpha = np.where(filled & ~region, 1.0, np.where(region, 1.0, 0.0))
    edge = filled.copy()
    e = filled.copy()
    e[1:] &= filled[:-1]; e[:-1] &= filled[1:]; e[:, 1:] &= filled[:, :-1]; e[:, :-1] &= filled[:, 1:]
    rim = filled & ~e
    alpha = np.where(rim, np.maximum(soft, 0.5), alpha) * c[..., 3]
    res = c.copy()
    res[..., 3] = alpha
    S = 256
    idx = (np.arange(S) * n / S).astype(int)
    res = res[idx][:, idx][::-1]
    img = bpy.data.images.new(key, S, S, alpha=True)
    img.pixels = res.ravel()
    img.filepath_raw = os.path.join(out, key + ".png")
    img.file_format = "PNG"
    img.save()
    print(key, "kept", round(float(filled.mean()), 3))
