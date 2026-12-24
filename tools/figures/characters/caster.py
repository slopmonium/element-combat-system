"""The Orator: tall and narrow, in a robe down to the ground, with a hood like a mitre, a long mask and
sleeves like bells. The staff ends in a crescent around a light."""
import numpy as np

from characters import foe_parts as foe
from kit.body.body import Body
from kit.body.skin import FORE
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.form import sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

BODY = Body(bulk=0.9, size=1.0)
SKIRT = foe.skirt_sheet(BODY.bulk, [(0.02, 0.150, 0.125), (-0.22, 0.205, 0.190), (-0.48, 0.262, 0.250), (-0.82, 0.325, 0.320)], 8)
EYE = [(0.016, 0.128), (0.070, 0.146), (0.064, 0.128), (0.030, 0.116)]
SOCKET = [(0.008, 0.130), (0.082, 0.162), (0.076, 0.118), (0.030, 0.102)]


def _staff():
    wood = foe.shaft([(-0.92, 0.012), (-0.86, 0.022), (-0.13, 0.018), (0.13, 0.018), (0.72, 0.022), (0.80, 0.040)], ("trim", "wood", "leather", "wood", "trim"), 6)
    half = [(0.0, 0, -0.76), (0.075, 0, -0.79), (0.150, 0, -0.90), (0.140, 0, -1.02), (0.060, 0, -1.14)]
    crescent = [sweep(np.array(half) * (side, 1, 1), [0.020, 0.028, 0.030, 0.024, 0.004], "trim", (0, 1, 0), 0.7, foe.SQUARE) for side in (-1, 1)]
    light = foe.shaft([(0.835, 0.012), (0.880, 0.066), (0.950, 0.066), (0.995, 0.012)], "glow", 6)
    return [foe.held(wood, *crescent), foe.held(light, finish="soft")]


def _sleeves(b):
    rows = [(0.01, 0.058, 0.060), (-0.08, 0.074, 0.080, 0.006), (-0.175, 0.096, 0.118, 0.022), (-0.20, 0.100, 0.124, 0.024)]
    form = foe.tube([(h, w * b, d * b, *back) for h, w, d, *back in rows], ("cloth", "cloth", "trim"), 8)
    return pair(Piece(foe.lined(form), "fore_r", FORE))


def _robe(degrees, band):
    """A pale panel in front, and a slit on each side of it that the legs pass through."""
    aside = min(degrees, 360 - degrees)
    if aside < 10:
        return "bone" if band < 3 else "accent"
    if aside < 40 and band > 0:
        return None
    return "accent" if band == 3 else "cloth"


def pieces():
    b = BODY.bulk
    return [
        foe.skull(),
        foe.hood([(-0.100, 0.160, 0.155, 0.004, 16), (-0.040, 0.118, 0.135, 0.004, 25), (0.050, 0.142, 0.168, 0.002, 40), (0.180, 0.156, 0.188, 0.004, 44), (0.320, 0.136, 0.168, 0.010, 41), (0.450, 0.082, 0.112, 0.024, 34), (0.570, 0.004, 0.006, 0.055, 20)], columns=9),
        foe.mask([(-0.070, 0.012, 0.140, 0.128), (0.030, 0.056, 0.156, 0.110), (0.125, 0.094, 0.162, 0.094), (0.225, 0.094, 0.158, 0.100), (0.345, 0.046, 0.134, 0.114)],
                 [("inner", SOCKET), ("glow", EYE), ("accent", [(0.0, 0.185), (0.018, 0.235), (0.0, 0.325), (-0.018, 0.235)]), ("trim", [(0.0, -0.045), (0.010, 0.020), (0.0, 0.095), (-0.010, 0.020)])]),
        foe.trunk(b, [(-0.06, 0.138, 0.114), (0.07, 0.116, 0.098), (0.21, 0.126, 0.106), (0.34, 0.150, 0.114), (0.43, 0.120, 0.090)], "cloth"),
        foe.mantle(b, [(0.490, 0.090, 0.085), (0.455, 0.210, 0.135), (0.270, 0.290, 0.180), (0.225, 0.302, 0.192)], ("accent", "accent", "trim"), 10, 0.045),
        foe.skirt(b, SKIRT, [(0.075, 0.116, 0.096), (-0.18, 0.196, 0.180), (-0.48, 0.262, 0.250), (-0.74, 0.312, 0.306), (-0.82, 0.328, 0.324)], _robe, 12, inside="bone"),
        *foe.belt(b, 0.138, 0.116, "accent"),
        *foe.arms(b, wide=0.82), *_sleeves(b), *foe.fists("under", 1.15), *foe.legs(b, wide=0.85), *foe.boots(b, cuff="leather", wide=0.85), *_staff(),
    ]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("3a2a26"), cloth=rgb("5e5474"), under=rgb("362f42"), metal=rgb("ece2d2"), bone=rgb("ece2d2"), trim=rgb("c9a25a"), wood=rgb("6b4a3a"), inner=rgb("1d1a24"), **TINTED),
    pieces=pieces, sheets=[SKIRT], weapon=Weapon(near=-0.92, reach=1.14, thick=0.025, edges=2),
)
