"""Rusk's mane, face and colours."""
import numpy as np

from kit.body.skin import HEAD
from kit.face.look import BrowShape, EyeShape, FaceLook, FacePaint, JawShape, MouthShape
from kit.parts import hair, head, tresses
from kit.shapes.form import Form
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece
from settings import TINTED

SKIN = rgb("dfb49e")
COLOURS = dict(skin=SKIN, hair=rgb("b06a4a"), fur=rgb("a39a98"), ridge=rgb("77696c"), pale=rgb("d9cdb9"), bone=rgb("efe5cd"), ink=rgb("2b2428"), hide=rgb("7a5644"),
               leather=rgb("59403a"), metal=rgb("e6e0d4"), trim=rgb("c99a4c"), **TINTED)


def colours(**more):
    return palette(**(COLOURS | more))


HAIRLINE = [(0, 0.180), (25, 0.178), (45, 0.164), (58, 0.138), (66, 0.105), (74, 0.075), (84, 0.090), (97, 0.112), (112, 0.095), (126, 0.055), (145, 0.036), (180, 0.026)]
MANE = tresses.sheet(0.44, rows=3, width=0.125, depth=0.115, spread=1.30)

## Over the forehead and into the face: degrees, height, distance, then width and shade.
STRAY = [
    ([(6, 0.212, 0.010), (14, 0.180, 0.030), (20, 0.130, 0.030), (17, 0.070, 0.022), (22, 0.018, 0.020)], 0.0150, 1.06),
    ([(2, 0.214, 0.010), (-6, 0.182, 0.032), (-8, 0.140, 0.032), (-3, 0.098, 0.030)], 0.0150, 0.98),
    ([(-8, 0.212, 0.010), (-20, 0.180, 0.032), (-28, 0.136, 0.032), (-27, 0.088, 0.024), (-34, 0.040, 0.022)], 0.0190, 1.02),
    ([(14, 0.210, 0.010), (30, 0.178, 0.032), (40, 0.136, 0.032), (43, 0.090, 0.024), (38, 0.050, 0.022)], 0.0200, 0.96),
    ([(-20, 0.208, 0.008), (-40, 0.176, 0.030), (-52, 0.130, 0.032), (-55, 0.076, 0.024), (-50, 0.020, 0.024)], 0.0220, 0.97),
    ([(28, 0.206, 0.008), (48, 0.172, 0.030), (58, 0.126, 0.032), (62, 0.066, 0.026), (58, 0.004, 0.026)], 0.0220, 1.04),
    ([(0, 0.214, 0.014), (6, 0.184, 0.040), (2, 0.142, 0.040), (7, 0.108, 0.036)], 0.0085, 1.14),
]


def mane():
    """Shaggy and never combed: thick locks of all lengths that burst out from under the hood."""
    form, fall, chance = hair.short(HAIRLINE), Form(), np.random.default_rng(11)
    for places, width, shade in STRAY:
        form.merge(hair.lock(places, width, shade=shade, steps=11, sharp=0.55, full=0.36, depth=0.38))
    layers = [ # where they begin, how low they end, how far off they stand, how wide, how many
        (0.120, -0.360, 0.046, 0.040, 13), (0.110, -0.250, 0.070, 0.041, 12), (0.100, -0.130, 0.092, 0.040, 11), (0.110, -0.030, 0.092, 0.036, 10)]
    for number, (top, low, off, width, count) in enumerate(layers):
        for step in range(count):
            degrees = 68 + (step + 0.5 * (number % 2)) / (count - 0.5) * 224 + chance.uniform(-5, 5)
            front = max(np.cos(np.radians(degrees)), 0.0)
            end = low + chance.uniform(-0.045, 0.045) + 0.08 * front
            out, flick, turn = off * chance.uniform(0.8, 1.25), chance.uniform(0.0, 0.050), chance.uniform(-13, 13)
            at = lambda share: 0.050 + (end - 0.050) * share
            fall.merge(tresses.strand([(degrees, top, 0.012), (degrees, 0.050, out * 0.95), (degrees + turn * 0.4, at(0.35), out * 1.25), (degrees + turn, at(0.7), out * 1.15), (degrees + turn * 1.9, at(1.0), out * 1.1 + flick)],
                                      width * chance.uniform(0.80, 1.15), shade=chance.uniform(0.90, 1.08), steps=13, full=0.42, sharp=0.75, depth=0.42, wave=chance.uniform(3, 9), turns=chance.uniform(0.9, 1.6), seed=chance.uniform(0, 6)))
    for side in (-1, 1): # over the shoulders to the front
        for places, width, shade in (
            ([(72, 0.110, 0.014), (66, 0.040, 0.036), (54, -0.050, 0.046), (45, -0.150, 0.062), (47, -0.235, 0.070)], 0.0270, 1.03),
            ([(80, 0.110, 0.014), (78, 0.030, 0.044), (68, -0.050, 0.058), (60, -0.130, 0.070), (56, -0.180, 0.084)], 0.0250, 0.94)):
            fall.merge(tresses.strand([(degrees * side + 3 * side * (side > 0), height + 0.02 * (side > 0) * (height < 0), out) for degrees, height, out in places], width, shade=shade, steps=13, full=0.45, sharp=0.7, wave=5, seed=side))
    return [Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points))), tresses.falling(fall, MANE)]


## Long narrow eyes that rise outward, half closed, under low straight brows; a wide mouth.
FACE = FaceLook(
    FacePaint(skin=SKIN, eyes=rgb("a9b83a"), ink=rgb("2c1a1c"), lips=rgb("a05a4c"), blush=0.10, painted_lips=0.18),
    EyeShape(
        upper=((-18.6, -7.4), (-16.4, -2.2), (-11.2, 2.8), (-4.0, 5.8), (4.8, 6.8), (13.0, 7.0), (19.2, 5.8), (23.2, 4.2)),
        lower=((-18.6, -7.4), (-14.2, -9.6), (-7.4, -10.4), (0.8, -9.8), (8.8, -7.6), (16.0, -3.0), (23.2, 4.2)),
        iris=(10.2, 11.8), lashes=0.90, wing=1.25),
    BrowShape(line=((-17.0, 14.0), (-8.0, 17.6), (4.0, 22.4), (15.0, 26.2), (27.0, 24.4)), thick=(2.4, 4.4, 4.4, 2.8, 0.0)),
    MouthShape(wide=11.6, corners=1.1), JawShape(broad=0.04, chin=0.05, long=0.0025))
