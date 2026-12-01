import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SOURCE = os.path.join(ROOT, "assets", "Icons", "Rock_Basic.png")
OUT = os.path.join(ROOT, "assets", "Icons", "LoadingScreen")
SIZE = 512
LINE = 13

MAIN = [(262, 60), (250, 118), (276, 168), (244, 222), (270, 276), (238, 330), (262, 384), (246, 450)]
BRANCHES = [
    [(250, 118), (204, 140), (176, 184)],
    [(276, 168), (326, 186), (352, 228)],
    [(244, 222), (196, 248)],
    [(270, 276), (330, 300), (360, 350)],
    [(238, 330), (184, 356), (160, 398)],
]
STAGES = [
    {"main": 3, "branches": []},
    {"main": 5, "branches": [0, 1]},
    {"main": len(MAIN), "branches": [0, 1, 2, 3, 4]},
]


def load_rock():
    rock = Image.open(SOURCE).convert("RGBA").resize((SIZE, SIZE), Image.LANCZOS)
    alpha = np.array(rock)[:, :, 3]
    inner = Image.fromarray(((alpha > 200) * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(25))
    return rock, inner


def draw_crack(points_list):
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    for points in points_list:
        if len(points) >= 2:
            draw.line(points, fill=(255, 255, 255, 90), width=LINE + 8, joint="curve")
    for points in points_list:
        if len(points) >= 2:
            draw.line(points, fill=(10, 10, 10, 255), width=LINE, joint="curve")
            for x, y in points:
                r = LINE // 2
                draw.ellipse((x - r, y - r, x + r, y + r), fill=(10, 10, 10, 255))
    return layer


def masked(layer, mask):
    pixels = np.array(layer)
    pixels[:, :, 3] = (pixels[:, :, 3].astype(np.float32) * (np.array(mask) / 255.0)).astype(np.uint8)
    return Image.fromarray(pixels)


def split_halves(rock):
    left_poly = [(0, 0), MAIN[0][0], *MAIN, (MAIN[-1][0], SIZE), (0, SIZE)]
    left_poly = [(0, 0), (MAIN[0][0], 0), *MAIN, (MAIN[-1][0], SIZE), (0, SIZE)]
    right_poly = [(SIZE, 0), (MAIN[0][0], 0), *MAIN, (MAIN[-1][0], SIZE), (SIZE, SIZE)]
    rock_alpha = np.array(rock)[:, :, 3]
    halves = []
    for poly in (left_poly, right_poly):
        region = Image.new("L", (SIZE, SIZE), 0)
        ImageDraw.Draw(region).polygon(poly, fill=255)
        pixels = np.array(rock).copy()
        pixels[:, :, 3] = np.minimum(rock_alpha, np.array(region))
        half = Image.fromarray(pixels)
        edge = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        ImageDraw.Draw(edge).line(MAIN, fill=(0, 0, 0, 255), width=18, joint="curve")
        edge_pixels = np.array(edge)
        edge_pixels[:, :, 3] = np.minimum(edge_pixels[:, :, 3], (rock_alpha > 0) * 255).astype(np.uint8)
        half = Image.alpha_composite(half, Image.fromarray(edge_pixels))
        halves.append(half)
    return halves


def main():
    os.makedirs(OUT, exist_ok=True)
    rock, inner = load_rock()
    for index, stage in enumerate(STAGES, start=1):
        paths = [MAIN[: stage["main"]]] + [BRANCHES[b] for b in stage["branches"]]
        layer = masked(draw_crack(paths), inner)
        layer.save(os.path.join(OUT, f"Crack{index}.png"))
    left, right = split_halves(rock)
    left.save(os.path.join(OUT, "HalfLeft.png"))
    right.save(os.path.join(OUT, "HalfRight.png"))
    sheet = Image.new("RGBA", (SIZE * 5, SIZE), (40, 44, 52, 255))
    for i in range(3):
        stage = Image.alpha_composite(rock, Image.open(os.path.join(OUT, f"Crack{i + 1}.png")))
        sheet.alpha_composite(stage, (SIZE * i, 0))
    sheet.alpha_composite(left.transform((SIZE, SIZE), Image.AFFINE, (1, 0, 30, 0, 1, 0)), (SIZE * 3, 0))
    sheet.alpha_composite(right.transform((SIZE, SIZE), Image.AFFINE, (1, 0, -30, 0, 1, 0)), (SIZE * 3, 0))
    sheet.alpha_composite(rock, (SIZE * 4, 0))
    sheet.save(os.path.join(OUT, "_sheet.png"))
    print("ok")


if __name__ == "__main__":
    sys.exit(main())
