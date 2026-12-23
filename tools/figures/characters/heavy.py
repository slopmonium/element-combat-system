"""The Enforcer: a wall of plates with a bucket for a helmet and the horns of a bull. The maul's head is
as wide as the chest behind it."""
import numpy as np

from characters import foe_parts as foe
from kit.body.body import Body
from kit.body.skin import FORE, HEAD, SHIN_PLATE, TORSO, hanging
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.form import around, sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.patch import Pattern, wrap
from kit.shapes.piece import Piece, pair
from settings import TINTED

BODY = Body(bulk=1.35) # the game makes the whole figure a third larger
SKIRT = foe.skirt_sheet(BODY.bulk, [(0.02, 0.140, 0.118), (-0.20, 0.175, 0.155), (-0.44, 0.200, 0.185)])
CAPE = foe.cape_sheet(BODY.bulk, 0.92)
SLIT = [(0.012, 0.150), (0.085, 0.172), (0.085, 0.140), (0.030, 0.126)]


def _maul():
    wood = foe.shaft([(-0.36, 0.020), (-0.31, 0.032), (-0.17, 0.022), (0.17, 0.024), (0.80, 0.024)], ("trim", "wood", "leather", "wood"), 6, (True, False))
    rows = [(-0.31, 0.135), (-0.275, 0.165), (-0.135, 0.165), (-0.105, 0.128), (0.105, 0.128), (0.135, 0.165), (0.275, 0.165), (0.31, 0.135)]
    head = foe.tube([(at, wide, wide * 0.94) for at, wide in rows], ("trim", "iron", "iron", "accent", "iron", "iron", "trim"), 8, (True, True), 22.5)
    return foe.held(wood, head.moved(turn=foe.ACROSS).moved(by=(0, 0, -0.95)))


def _helmet():
    rows = [(-0.010, 0.112, 0.128, 0.004), (0.110, 0.124, 0.142, 0.004), (0.205, 0.122, 0.140, 0.006), (0.235, 0.122, 0.140, 0.006), (0.300, 0.088, 0.104, 0.010), (0.330, 0.030, 0.036, 0.012)]
    bucket = foe.tube(rows, ("metal", "metal", "trim", "metal", "metal"), 8, (False, True), 22.5)
    crest = sweep([(0, 0.215, -0.150), (0, 0.330, -0.120), (0, 0.415, 0.010), (0, 0.350, 0.150), (0, 0.170, 0.215)], [0.010, 0.030, 0.052, 0.046, 0.008], "accent", (1, 0, 0), 0.42, foe.SQUARE)
    return [Piece(bucket, "head", HEAD, "cut"), Piece(crest, "head", HEAD, "cut")]


def _tabard(b):
    def surface(across, along):
        return around(across * 26, (0.146 + 0.110 * along) * b, (0.128 + 0.110 * along) * b, 0.055 - along * (0.52 + 0.10 * (1 - np.abs(across))))
    form = wrap(Pattern(np.array([-1, 0, 1.0]), np.array([0, 0.45, 0.88, 1.0]), lambda _u, v: "trim" if v > 0.88 else "accent"), surface, 0.012, "lining")
    return Piece(form, "hips", hanging(SKIRT))


def _bracers(b):
    form = foe.tube([(-0.075, 0.072 * b, 0.076 * b), (-0.105, 0.076 * b, 0.080 * b), (-0.205, 0.052 * b, 0.056 * b)], ("trim", "metal"), 7)
    return pair(Piece(form, "fore_r", FORE, "cut"))


def _greaves(b):
    form = foe.tube([(0.045, 0.040 * b, 0.048 * b, -0.020), (-0.030, 0.082 * b, 0.092 * b, -0.008), (-0.075, 0.078 * b, 0.088 * b), (-0.350, 0.068 * b, 0.076 * b)], ("trim", "trim", "metal"), 7)
    return pair(Piece(form, "shin_r", SHIN_PLATE, "cut"))


def pieces():
    b = BODY.bulk
    return [
        *_helmet(),
        foe.mask([(-0.045, 0.050, 0.140, 0.105), (0.060, 0.096, 0.172, 0.100), (0.150, 0.106, 0.176, 0.098), (0.215, 0.098, 0.160, 0.104)],
                 [("inner", [(0.006, 0.150), (0.094, 0.182), (0.094, 0.130), (0.030, 0.114)]), ("glow", SLIT), *(("inner", [(0.022, low), (0.060, low + 0.012), (0.060, low + 0.026), (0.022, low + 0.014)]) for low in (0.010, 0.055))], "metal", "cut"),
        *foe.horn([(0.105, 0.215, 0.000), (0.125, 0.220, 0.000), (0.235, 0.235, -0.020), (0.300, 0.330, -0.050), (0.285, 0.455, -0.090), (0.265, 0.500, -0.105)], [0.034, 0.044, 0.040, 0.030, 0.014, 0.002]),
        Piece(foe.tube([(0.10, 0.128 * b, 0.112 * b), (0.20, 0.146 * b, 0.128 * b), (0.33, 0.172 * b, 0.146 * b), (0.43, 0.128 * b, 0.108 * b), (0.505, 0.084, 0.090)], ("iron", "metal", "metal", "trim"), 8, start=22.5), "torso", TORSO, "cut"),
        foe.trunk(b, [(-0.07, 0.132, 0.112), (0.05, 0.120, 0.102), (0.14, 0.118, 0.102)], "under"),
        Piece(foe.spike((0, 0.335, -0.128 * b), (0, 0.05, -1), 0.050, 0.055, "glow"), "torso", TORSO, "cut"),
        foe.skirt(b, SKIRT, [(0.065, 0.118, 0.100), (-0.16, 0.168, 0.148), (-0.38, 0.196, 0.180), (-0.42, 0.202, 0.186)], ("cloth", "cloth", "trim"), 10), _tabard(b),
        *foe.belt(b, 0.144, 0.126, low=0.045, high=0.125), foe.cape(b, CAPE),
        *foe.arms(b, "under", 1.05, 5), *_bracers(b), *foe.fists("iron", 1.4),
        *foe.shoulder_caps([(-0.120, 0.150, 0.158), (-0.085, 0.156, 0.164), (0.010, 0.138, 0.146), (0.018, 0.118, 0.126), (0.100, 0.052, 0.058)], ("trim", "metal", "trim", "metal"), 7),
        *foe.legs(b, wide=1.05), *_greaves(b), *foe.boots(b, "iron", wide=1.1, shafts=False), _maul(),
    ]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("3a2a26"), cloth=rgb("54505f"), under=rgb("34303c"), metal=rgb("8a8794"), trim=rgb("c9a25a"), iron=rgb("5f5c69"), wood=rgb("6b4a3a"), inner=rgb("1d1a24"), **TINTED),
    pieces=pieces, sheets=[CAPE, SKIRT], weapon=Weapon(near=0.0, reach=1.12, thick=0.05, edges=2), # the pommel may touch: kept clear, it tips the maul up in a blow
)
