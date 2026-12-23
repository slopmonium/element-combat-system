"""Paints writing.png: one line of flowing writing that nobody can read. It repeats from side
to side. A: the strokes, made with a broad nib. RGB is white."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

OUT_DIR = Path(__file__).resolve().parents[2] / 'assets/textures'

W, H, FINE = 1024, 128, 4
BASE, WAIST, TOP, TAIL = 84, 50, 10, 120
chance = np.random.default_rng(11)
ink = Image.new('L', (W * FINE, H * FINE), 0)
pen = ImageDraw.Draw(ink)
NIB = np.array([np.cos(np.radians(-38)), np.sin(np.radians(-38))])  # held at a slant


def stroke(points, broad=5.2, steps=14):
    """Follows the points smoothly. It comes out thick across the nib and thin along it."""
    p = np.array(points, float)
    p = np.concatenate([p[:1], p, p[-1:]])
    t = np.linspace(0, 1, steps, endpoint=False)[:, None]
    path = [0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t**2 + (3 * b - a - 3 * c + d) * t**3)
            for a, b, c, d in zip(p, p[1:], p[2:], p[3:])]
    path = np.concatenate(path + [p[-1:]])
    for shift in (-W, 0, W):
        spots = (path + (shift, 0)) * FINE
        for one, other in zip(spots[:-1], spots[1:]):
            n = NIB * broad * FINE
            pen.polygon([tuple(c) for c in (one - n, one + n, other + n, other - n)], fill=255)
            pen.line([tuple(one), tuple(other)], fill=255, width=int(2.2 * FINE))


def diamond(x, y, size=6.0):
    for shift in (-W, 0, W):
        pen.polygon([((x + shift + dx * size) * FINE, (y + dy * size) * FINE) for dx, dy in ((-1, 0), (0, -1.2), (1, 0), (0, 1.2))], fill=255)


# Every sign is written from the line it stands on and comes back to it: places in it, and its width.
SIGNS = [
    ([(3, BASE - 8), (13, WAIST), (20, WAIST + 8), (15, BASE), (22, BASE)], 22),  # a wave
    ([(8, BASE - 20), (18, TOP + 6), (12, TOP), (7, TOP + 14), (9, BASE - 6), (18, BASE)], 18),  # a tall loop
    ([(10, WAIST + 2), (22, WAIST + 4), (10, WAIST - 2), (4, BASE - 12), (14, BASE + 1), (26, BASE - 4)], 26),  # a bowl
    ([(8, WAIST), (14, BASE), (12, TAIL - 4), (2, TAIL), (2, TAIL - 14), (24, BASE - 4)], 24),  # a tail
    ([(4, WAIST + 6), (12, WAIST), (12, BASE), (20, WAIST + 2), (26, WAIST + 4), (25, BASE), (34, BASE - 2)], 34),  # two arches
    ([(10, WAIST - 14), (22, TOP + 4), (30, TOP + 16), (6, WAIST + 6), (18, BASE + 2), (32, BASE - 6)], 32),  # a crest
]

at = 10.0
while at < W - 60:
    word, start = [(at, BASE - 2)], at
    for _ in range(chance.integers(3, 8)):
        places, wide = SIGNS[chance.integers(len(SIGNS))]
        word += [(at + x, y + chance.normal(0, 1.4)) for x, y in places]
        at += wide + 3
        if at > W - 40:
            break
    word += [(at + 9, BASE - 7), (at + 15, BASE - 12)]
    stroke(word)
    if chance.random() < .6:
        diamond(start + (at - start) * chance.uniform(.3, .8), chance.choice([TOP + 14, TAIL - 9]))
    at += 32
    if chance.random() < .3 and at < W - 60:
        diamond(at - 6, (BASE + WAIST) / 2, 7)
        at += 18

shape = np.array(ink.resize((W, H), Image.LANCZOS))
Image.fromarray(np.dstack([np.full_like(shape, 255)] * 3 + [shape]), 'RGBA').save(OUT_DIR / 'writing.png')
