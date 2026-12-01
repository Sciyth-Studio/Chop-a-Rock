import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets" / "Icons" / "Logo" / "Logo_Raw.webp"
OUT = ROOT / "assets" / "Icons" / "Logo"
WIDTH = 1024
THICKNESS = 0.012
ALPHA_LOW = 150
ALPHA_HIGH = 230
MIN_ISLAND = 400


def cutout(image: Image.Image) -> Image.Image:
    pixels = np.array(image.convert("RGBA")).astype(np.float32)
    alpha = pixels[..., 3]
    ramp = np.clip((alpha - ALPHA_LOW) / (ALPHA_HIGH - ALPHA_LOW), 0, 1)
    ramp = ramp * ramp * (3 - 2 * ramp)
    solid = ramp > 0
    labels, count = ndimage.label(solid)
    sizes = ndimage.sum(solid, labels, range(1, count + 1))
    small = np.isin(labels, [i + 1 for i, s in enumerate(sizes) if s < MIN_ISLAND])
    ramp[small] = 0
    rgba = np.dstack([pixels[..., :3], ramp * 255]).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def outline(image: Image.Image) -> Image.Image:
    bbox = image.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
    image = image.crop(bbox)
    ring_px = round(WIDTH * THICKNESS)
    content = WIDTH - 2 * (ring_px + 4)
    scale = content / image.width
    image = image.resize((content, round(image.height * scale)), Image.LANCZOS)
    height = image.height + 2 * (ring_px + 4)
    canvas = Image.new("RGBA", (WIDTH, height), (0, 0, 0, 0))
    canvas.paste(image, (ring_px + 4, ring_px + 4))
    pixels = np.array(canvas).astype(np.float32) / 255
    alpha = pixels[..., 3]
    distance = ndimage.distance_transform_edt(alpha < 0.5)
    ring = np.clip(ring_px + 0.5 - distance, 0, 1)
    outline_alpha = np.maximum(ring, alpha)
    rgb = pixels[..., :3] * alpha[..., None]
    result = np.dstack([rgb, outline_alpha])
    return Image.fromarray((result * 255 + 0.5).astype(np.uint8), "RGBA")


def main() -> int:
    raw = Image.open(SOURCE)
    cut = cutout(raw)
    cut.save(OUT / "Logo_Cutout.png")
    final = outline(cut)
    final.save(OUT / "Logo.png")
    preview = Image.new("RGBA", final.size, (40, 120, 230, 255))
    preview.alpha_composite(final)
    preview.convert("RGB").save(OUT / "_preview.png")
    print(final.size)
    return 0


if __name__ == "__main__":
    sys.exit(main())
