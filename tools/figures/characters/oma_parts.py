"""Oma's hair, face, shield, lantern and colours."""
import numpy as np

from kit.body.skin import HEAD
from kit.body.weapon import Weapon
from kit.face.look import BrowShape, EyeShape, FaceLook, FacePaint, MouthShape
from kit.parts import braids, hair, head, tresses
from kit.shapes.form import Form, ball, sweep, unit
from kit.shapes.paint import Stuff, palette, rgb
from kit.shapes.piece import Piece
from settings import TINTED

WEAPON = Weapon(near=-0.14, reach=0.63, thick=0.05, edges=2)

SKIN = rgb("b58a78")
COLOURS = dict(skin=SKIN, hair=rgb("d6c9d3"), metal=rgb("d9ccbc"), trim=rgb("dca655"), iron=Stuff(rgb("8d7f88"), 0.45, 0.4), fire=Stuff(rgb("ffc062"), glow=1.0),
               wood=rgb("a26d4d"), pale=rgb("f2e6d4"), hide=rgb("7d5548"), fur=rgb("f6ece2"), **TINTED)


def colours(**more):
    return palette(**(COLOURS | more))


HAIRLINE = [(0, 0.166), (25, 0.164), (45, 0.152), (58, 0.130), (66, 0.105), (74, 0.075), (84, 0.090), (97, 0.112), (112, 0.095), (126, 0.055), (145, 0.036), (180, 0.026)]
NAPE = (0.0, 0.122, 0.116)
BRAID = tresses.sheet(0.72, columns=(165.0, 195.0), rows=5)

FRINGE = [ # degrees, height and distance from the head from the root to the tip, then width and shade
    ([(22, 0.206, 0.010), (38, 0.200, 0.034), (54, 0.158, 0.040), (64, 0.088, 0.018)], 0.0260, 1.00),
    ([(16, 0.210, 0.012), (27, 0.206, 0.038), (39, 0.162, 0.044), (49, 0.096, 0.018)], 0.0255, 1.05),
    ([(11, 0.212, 0.012), (17, 0.208, 0.040), (25, 0.164, 0.046), (33, 0.103, 0.019)], 0.0240, 0.97),
    ([(7, 0.212, 0.012), (8, 0.208, 0.041), (12, 0.166, 0.047), (17, 0.110, 0.020)], 0.0225, 1.04),
    ([(3, 0.212, 0.012), (-2, 0.208, 0.041), (-2, 0.166, 0.047), (1, 0.104, 0.019)], 0.0230, 0.98),
    ([(-3, 0.212, 0.012), (-13, 0.208, 0.040), (-16, 0.164, 0.046), (-16, 0.108, 0.019)], 0.0230, 1.05),
    ([(-9, 0.210, 0.012), (-25, 0.205, 0.038), (-32, 0.162, 0.044), (-34, 0.098, 0.018)], 0.0250, 0.97),
    ([(-17, 0.207, 0.010), (-38, 0.200, 0.034), (-51, 0.158, 0.040), (-56, 0.088, 0.018)], 0.0260, 1.03),
    ([(4, 0.214, 0.016), (3, 0.214, 0.049), (5, 0.176, 0.055), (10, 0.126, 0.031)], 0.0085, 1.09),
    ([(-6, 0.213, 0.016), (-19, 0.213, 0.047), (-24, 0.174, 0.053), (-26, 0.120, 0.030)], 0.0085, 1.09),
    ([(18, 0.213, 0.016), (32, 0.212, 0.046), (45, 0.172, 0.052), (56, 0.116, 0.030)], 0.0085, 1.09),
]

## Drafts of other fringes. B is swept from a parting on her left, C is a curtain, D has one long lock between the eyes.
SWEPT = [
    ([(-20, 0.210, 0.010), (8, 0.211, 0.038), (42, 0.174, 0.046), (65, 0.074, 0.022)], 0.0275, 1.02),
    ([(-26, 0.208, 0.012), (-5, 0.210, 0.042), (25, 0.170, 0.050), (52, 0.086, 0.022)], 0.0280, 0.97),
    ([(-28, 0.207, 0.012), (-12, 0.209, 0.042), (12, 0.166, 0.050), (38, 0.098, 0.022)], 0.0275, 1.04),
    ([(-30, 0.206, 0.012), (-18, 0.208, 0.041), (0, 0.164, 0.048), (23, 0.105, 0.021)], 0.0255, 0.98),
    ([(-31, 0.206, 0.012), (-24, 0.206, 0.040), (-12, 0.162, 0.046), (7, 0.108, 0.020)], 0.0235, 1.05),
    ([(-32, 0.205, 0.012), (-30, 0.205, 0.038), (-24, 0.160, 0.044), (-10, 0.110, 0.019)], 0.0215, 0.97),
    ([(-33, 0.205, 0.011), (-34, 0.204, 0.037), (-34, 0.158, 0.043), (-25, 0.104, 0.019)], 0.0240, 1.05),
    ([(-33, 0.205, 0.010), (-40, 0.202, 0.034), (-46, 0.156, 0.040), (-43, 0.094, 0.018)], 0.0255, 1.00),
    ([(-34, 0.204, 0.010), (-44, 0.200, 0.032), (-56, 0.156, 0.038), (-62, 0.078, 0.018)], 0.0250, 0.98),
    ([(-24, 0.210, 0.016), (0, 0.215, 0.050), (26, 0.182, 0.059), (56, 0.104, 0.036)], 0.0085, 1.09),
    ([(-29, 0.209, 0.016), (-15, 0.213, 0.049), (6, 0.174, 0.057), (30, 0.116, 0.033)], 0.0085, 1.09),
]
_HALF = [
    ([(4, 0.212, 0.010), (18, 0.210, 0.042), (42, 0.170, 0.052), (62, 0.090, 0.034), (70, 0.026, 0.030)], 0.0270, 1.00),
    ([(3, 0.212, 0.012), (11, 0.210, 0.043), (28, 0.168, 0.051), (48, 0.088, 0.024)], 0.0270, 1.05),
    ([(2, 0.212, 0.012), (7, 0.209, 0.042), (17, 0.165, 0.048), (33, 0.102, 0.021)], 0.0240, 0.97),
    ([(1, 0.212, 0.012), (3, 0.208, 0.041), (7, 0.164, 0.046), (17, 0.111, 0.020)], 0.0190, 1.04),
    ([(3, 0.214, 0.016), (13, 0.214, 0.050), (31, 0.178, 0.059), (54, 0.108, 0.036)], 0.0085, 1.09)]
CURTAIN = [([(degrees * side - (2 if side < 0 else 0), *rest) for degrees, *rest in places], width * (1 if side > 0 else 0.95), shade) for side in (1, -1) for places, width, shade in _HALF]
CURTAIN.append(([(0, 0.212, 0.012), (-1, 0.208, 0.040), (-2, 0.162, 0.045), (-1, 0.113, 0.019)], 0.0150, 0.96))
LONG_LOCK = [
    ([(20, 0.206, 0.010), (40, 0.200, 0.036), (57, 0.158, 0.044), (68, 0.066, 0.028)], 0.0280, 1.00),
    ([(14, 0.210, 0.012), (27, 0.206, 0.040), (39, 0.162, 0.047), (52, 0.090, 0.024)], 0.0280, 1.05),
    ([(9, 0.212, 0.012), (15, 0.208, 0.042), (22, 0.164, 0.049), (32, 0.104, 0.022)], 0.0265, 0.97),
    ([(-6, 0.212, 0.012), (-14, 0.208, 0.041), (-18, 0.164, 0.048), (-24, 0.106, 0.021)], 0.0265, 0.98),
    ([(-12, 0.210, 0.012), (-28, 0.205, 0.039), (-37, 0.162, 0.046), (-46, 0.092, 0.024)], 0.0275, 1.04),
    ([(-19, 0.206, 0.010), (-42, 0.200, 0.035), (-57, 0.158, 0.043), (-66, 0.070, 0.028)], 0.0275, 0.98),
    ([(3, 0.213, 0.014), (2, 0.212, 0.050), (-3, 0.158, 0.058), (3, 0.064, 0.030)], 0.0235, 1.05),
    ([(6, 0.214, 0.016), (9, 0.214, 0.050), (9, 0.172, 0.058), (15, 0.092, 0.036)], 0.0085, 1.09),
    ([(-16, 0.212, 0.016), (-32, 0.212, 0.046), (-46, 0.172, 0.054), (-57, 0.108, 0.034)], 0.0085, 1.09),
]


def crown(fringe):
    """Combed back to the nape, a fringe, and long pieces in front of the ears."""
    form = hair.scalp(HAIRLINE, NAPE)
    for places, width, shade in fringe:
        form.merge(hair.lock(places, width, shade=shade, steps=10, sharp=0.55))
    for side in (-1, 1):
        for places, width, shade in (
            ([(60, 0.200, 0.006), (74, 0.168, 0.030), (77, 0.090, 0.028), (69, 0.020, 0.024), (74, -0.038, 0.040)], 0.0200, 1.02),
            ([(72, 0.186, 0.002), (86, 0.140, 0.022), (86, 0.070, 0.020), (80, 0.030, 0.022), (88, -0.008, 0.042)], 0.0150, 0.95)):
            form.merge(hair.lock([(degrees * side, *rest) for degrees, *rest in places], width, shade=shade, steps=12, full=0.40))
        # Swept back over the ears.
        for degrees, high, width, shade in ((80, 0.134, 0.0200, 1.03), (88, 0.104, 0.0200, 0.95), (104, 0.074, 0.0170, 1.02)):
            form.merge(hair.lock([(degrees * side, high, 0.004), ((degrees + 26) * side, high - 0.008, 0.016), ((degrees + 58) * side, high * 0.6 + 0.040, 0.012), ((degrees + 82) * side, 0.110, 0.004)], width, shade=shade, steps=9, full=0.40, sharp=0.35, depth=0.30))
        for places, width in (([(150, 0.044, 0.002), (160, 0.006, 0.014), (150, -0.040, 0.012)], 0.0110), ([(128, 0.070, 0.002), (134, 0.020, 0.016), (126, -0.030, 0.020)], 0.0115)):
            form.merge(hair.lock([(degrees * side, *rest) for degrees, *rest in places], width, shade=0.97, steps=7))
    return Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points)))


def wreath():
    """A braid laid around the head like a crown."""
    path = [hair.on_head(degrees, height, 0.014) for degrees, height in ((0, 0.219), (45, 0.208), (90, 0.176), (135, 0.134), (180, 0.110), (225, 0.134), (270, 0.176), (315, 0.208))]
    form = braids.braid(path, hair.away, 0.0265, 21, loop=True)
    return Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points)))


def braid(off=0.0):
    """A thick one down her back, tied with a ribbon. It hangs [off] metres further out for what she
    wears below it."""
    path = [hair.on_head(180, 0.128, -0.002), hair.on_head(180, 0.060, 0.026), hair.on_head(180, -0.040, 0.056 + off * 0.8), hair.on_head(180, -0.180, 0.088 + off), hair.on_head(180, -0.350, 0.092 + off * 0.9), hair.on_head(180, -0.520, 0.086 + off * 0.8)]
    form = braids.braid(path, lambda _p: (0, 0.1, 1), 0.052, 13, taper=lambda share: np.interp(share, [0, 0.10, 0.45, 1], [0.55, 0.92, 1.0, 0.58]), steps=9)
    form.merge(ball(0.034, "hair", path[0] + (0, 0.004, -0.004), (1, 1, 0.6), 10, 6, 0.92)) # where it begins
    end = path[-1]
    for aside, back, long, width, shade in ((0.000, 0.004, 0.140, 0.026, 1.0), (0.022, 0.000, 0.115, 0.019, 0.94), (-0.022, 0.002, 0.120, 0.019, 1.05), (0.010, 0.016, 0.100, 0.015, 1.08), (-0.010, -0.012, 0.105, 0.017, 0.92)):
        form.merge(hair.tuft([end + (0, 0.010, 0), end + (aside * 1.3, -long * 0.45, back * 1.6), end + (aside * 0.9, -long, back)], width, lambda _p: (0, 0.1, 1), shade=shade, steps=8, start=0.45, full=0.40))
    tie, turn = Form(), np.linspace(0, 2 * np.pi, 13)[:-1]
    for step, (stuff, thick) in enumerate((("accent", 0.0095), ("trim", 0.0055), ("accent", 0.0095))):
        ring = end + (0, 0.014 - 0.013 * step, 0) + np.stack([np.cos(turn) * 0.0225, 0 * turn, np.sin(turn) * 0.0195], axis=-1)
        tie.merge(sweep(ring, thick, stuff, (0, 1, 0), 1.0, loop=True))
    return [tresses.falling(form, BRAID), Piece(head.placed(tie), "head", tresses.hanging(BRAID))]


def hair_and_braids(off=0.0, fringe=FRINGE):
    return [crown(fringe), wreath(), *braid(off)]


## Warm and unhurried: round lids that sink toward the outer corner, soft brows, and a mouth about to smile.
FACE = FaceLook(
    FacePaint(skin=SKIN, eyes=rgb("d58a3a"), ink=rgb("3a2430"), lips=rgb("9c4d44"), blush=0.24, painted_lips=0.38),
    EyeShape(
        upper=((-18.2, -5.4), (-16.0, 1.4), (-11.2, 7.6), (-4.0, 11.0), (4.8, 11.2), (12.6, 8.2), (17.6, 3.2), (20.2, -1.6)),
        lower=((-18.2, -5.4), (-14.6, -9.4), (-8.0, -12.4), (0.5, -13.4), (8.6, -12.6), (15.0, -8.8), (20.2, -1.6)),
        iris=(12.0, 14.4), lashes=1.05, wing=0.95),
    BrowShape(line=((-17.5, 29.4), (-8.0, 31.8), (4.0, 32.6), (15.0, 30.6), (25.0, 25.0)), thick=(1.6, 3.2, 3.6, 2.4, 0.0)),
    MouthShape(wide=9.8, corners=1.0))
