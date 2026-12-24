"""The Rabble: one of a mob of small rioters. A head too large for the body behind a mask knocked together from
scrap, hair like a flame, large ears and hands, and a powder keg on the back that goes up with whoever carries it.
In the hand is a jug of oil with a burning rag."""
import numpy as np

from characters import foe_parts as foe
from characters.ember_parts import FIRE
from kit.body.body import Body
from kit.body.skin import HEAD, SPINE, TORSO
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.form import Form, sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

BODY = Body(bulk=1.15, size=0.60, head=1.62, neck=0.6, trunk=0.80, shoulders=0.92, hips=0.95, upper_arm=1.0, forearm=1.12, hand=1.50, thigh=0.62, shin=0.60, foot=1.25)
SKIRT = foe.skirt_sheet(BODY.bulk, [(0.02, 0.170, 0.150), (-0.14, 0.215, 0.200), (-0.32, 0.245, 0.240)])

## One eye is large and round, the other squints: nobody made this mask twice.
WIDE_EYE = [(-0.026, 0.150), (-0.050, 0.190), (-0.086, 0.180), (-0.094, 0.142), (-0.066, 0.118)]
SQUINT = [(0.024, 0.140), (0.086, 0.176), (0.092, 0.146), (0.056, 0.128)]
GRIN = [(0.0, 0.022), (0.0, 0.070), (0.050, 0.076), (0.104, 0.104), (0.078, 0.046), (0.040, 0.020)]


def _around(polygon, wider):
    """The same shape, larger by a few millimetres."""
    points = np.array(polygon)
    away = points - points.mean(axis=0)
    return [tuple(point) for point in points + away / np.linalg.norm(away, axis=1, keepdims=True) * wider]


def _teeth():
    upper = [[(x - 0.014, y), (x + 0.014, y + tilt), (x, y - 0.030)] for x, y, tilt in ((-0.070, 0.090, -0.012), (-0.030, 0.077, -0.003), (0.012, 0.073, 0.001), (0.052, 0.080, 0.008))]
    lower = [[(x - 0.013, y), (x + 0.013, y + tilt), (x, y + 0.026)] for x, y, tilt in ((-0.050, 0.026, -0.004), (0.032, 0.020, 0.003), (0.068, 0.036, 0.008))]
    return [("bone", tooth) for tooth in upper + lower]


def _mask():
    rows = [(-0.030, 0.066, 0.140, 0.122), (0.030, 0.112, 0.162, 0.106), (0.110, 0.134, 0.168, 0.094), (0.200, 0.128, 0.162, 0.096), (0.285, 0.086, 0.140, 0.110)]
    mouth = [("inner", GRIN), ("inner", [(-x, y) for x, y in GRIN])]
    patch = [("metal", [(0.0, 0.215), (0.0, 0.270), (0.070, 0.258), (0.082, 0.204)]), ("accent", [(-0.106, 0.216), (-0.092, 0.236), (-0.044, 0.104), (-0.058, 0.100)])]
    return foe.mask(rows, [("inner", _around(WIDE_EYE, 0.012)), ("inner", _around(SQUINT, 0.011)), ("fire", WIDE_EYE), ("fire", SQUINT), *mouth, *_teeth(), *patch], "plank")


def _skull():
    """Fills the mask from behind, so that no gap shows from the side."""
    rows = [(-0.055, 0.060, 0.080, -0.020), (0.015, 0.108, 0.128, -0.006), (0.110, 0.130, 0.142, 0.004), (0.200, 0.126, 0.140, 0.006), (0.275, 0.088, 0.104, 0.004), (0.305, 0.030, 0.040, 0.004)]
    return Piece(foe.tube(rows, ("hide", "hide", "leather", "accent", "accent"), 8, (False, True), 22.5), "head", HEAD)


def _braces(b):
    """What the keg hangs from: up the front and over the shoulders."""
    path = [(0.080, 0.095, -0.108), (0.084, 0.21, -0.106), (0.092, 0.34, -0.098), (0.096, 0.462, -0.040), (0.092, 0.450, 0.090)]
    return pair(Piece(sweep(np.array(path) * (b, 1, b), [0.020] * 5, "leather", (0, 0, -1), 0.4, foe.SQUARE), "torso", SPINE, "cut"))


def _flame(at, lean, ahead, long, wide, curl):
    """A lock like a tongue of fire, leaning toward the side and to the front or back, in degrees. Its tip
    curls aside by [curl] of its length."""
    shares = np.array([0, 0.28, 0.62, 1.0])
    rows = [(long * share, wide * across, wide * across * 0.75) for share, across in zip(shares, (0.75, 1.0, 0.62, 0.03))]
    form = foe.tube(rows, ("accent", "accent", "fire"), 5)
    up = form.points[:, 1] / long
    form.points[:, 0] += long * curl * (up ** 2 - 0.75 * up)
    a, b = np.radians(-lean), np.radians(ahead)
    side = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])
    back = np.array([[1, 0, 0], [0, np.cos(b), np.sin(b)], [0, -np.sin(b), np.cos(b)]])
    return form.moved(at, turn=side @ back)


def _hair():
    """It blows to one side and back, so that nobody takes it for a crown."""
    locks = [_flame((0.005, 0.215, -0.030), 2, -10, 0.400, 0.105, -0.55), _flame((0.070, 0.205, -0.020), 20, -12, 0.270, 0.078, -0.7),
             _flame((-0.072, 0.200, -0.015), -20, -12, 0.215, 0.074, -0.5), _flame((0.030, 0.190, 0.060), 8, -40, 0.330, 0.105, -0.5), _flame((-0.045, 0.165, 0.080), -14, -62, 0.260, 0.088, -0.5)]
    return Piece(Form().merge(*locks), "head", HEAD, "cut")


def _ears():
    path = [(0.090, 0.130, 0.020), (0.160, 0.150, 0.035), (0.230, 0.200, 0.075), (0.290, 0.215, 0.120)]
    outside = sweep(path, [0.034, 0.052, 0.034, 0.003], "hide", (0, 0, -1), 0.35, foe.SQUARE)
    return pair(Piece(outside, "head", HEAD, "cut"))


def _keg():
    barrel = foe.tube([(-0.050, 0.110, 0.110), (0.020, 0.138, 0.138), (0.055, 0.146, 0.146), (0.270, 0.146, 0.146), (0.305, 0.138, 0.138), (0.375, 0.110, 0.110)],
                      ("wood", "metal", "wood", "metal", "wood"), 9, (True, True))
    sign = Form().add([(0, 0.075, 0.151), (0.055, 0.160, 0.143), (0, 0.250, 0.151), (-0.055, 0.160, 0.143)], [(0, 1, 2, 3)], "accent")
    fuse = sweep([(0.05, 0.360, 0.04), (0.08, 0.430, 0.06), (0.14, 0.475, 0.07), (0.20, 0.465, 0.07)], [0.012, 0.012, 0.011, 0.010], "bone", (0, 0, 1), section=foe.SQUARE)
    spark = foe.tube([(-0.034, 0.003, 0.003), (0, 0.030, 0.030), (0.034, 0.003, 0.003)], "fire", 4).moved((0.215, 0.462, 0.070))
    a = np.radians(9)
    lean = np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]])
    return Piece(Form().merge(barrel, sign, fuse, spark).moved((0, 0.045, 0.235), turn=lean), "torso", TORSO, "cut")


def _jug():
    clay = foe.shaft([(-0.040, 0.030), (-0.010, 0.070), (0.050, 0.092), (0.105, 0.070), (0.135, 0.026), (0.170, 0.034)], ("wood", "wood", "accent", "wood", "wood"), 8)
    rag = foe.shaft([(0.165, 0.022), (0.215, 0.038), (0.250, 0.030), (0.330, 0.003)], ("bone", "fire", "fire"), 5, (False, False))
    return foe.held(clay, rag, finish="cut")


def _scarf(b):
    return Piece(foe.tube([(0.370, 0.150 * b, 0.115 * b), (0.425, 0.158 * b, 0.128 * b), (0.480, 0.110 * b, 0.105 * b)], "accent", 8, start=22.5), "torso", SPINE, "cut")


def pieces():
    b = BODY.bulk
    return [
        _skull(), _mask(), _hair(), *_ears(), _keg(), _scarf(b),
        foe.trunk(b, [(-0.06, 0.146, 0.126), (0.07, 0.146, 0.130), (0.21, 0.140, 0.120), (0.34, 0.150, 0.112), (0.43, 0.120, 0.090)], "cloth"),
        *_braces(b),
        foe.skirt(b, SKIRT, [(0.075, 0.148, 0.130), (-0.10, 0.212, 0.196), (-0.25, 0.246, 0.240)], ("cloth", "accent"), 10, 0.085),
        *foe.belt(b, 0.158, 0.140), *foe.arms(b, ("cloth", "cloth", "hide", "hide", "bone", "bone"), 0.95), *foe.fists("hide", 1.1),
        *foe.legs(b, "under", 1.05), *foe.boots(b, "leather", "bone", 1.05), _jug(),
    ]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("3a2a26"), cloth=rgb("a08a72"), under=rgb("5a4c5c"), metal=rgb("a9a3a6"), bone=rgb("e8dfca"), trim=rgb("c9a25a"), wood=rgb("9a6a48"), plank=rgb("d9c096"), hide=rgb("86606a"), inner=rgb("1d1a24"), fire=FIRE, **TINTED),
    pieces=pieces, sheets=[SKIRT], weapon=Weapon(near=0.10, reach=0.33, thick=0.09, edges=2),
)
