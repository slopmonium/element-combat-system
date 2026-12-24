"""Wren's hair, face, spear and colours."""
import numpy as np

from kit.body.skin import HEAD
from kit.body.weapon import Weapon
from kit.face.look import BrowShape, EyeShape, FaceLook, FacePaint, JawShape, MouthShape
from kit.parts import hair, head, spears
from kit.shapes.paint import Stuff, palette, rgb
from kit.shapes.piece import Piece
from settings import TINTED

AHEAD, BEHIND = 1.10, 0.72 ## how far the spear reaches from his right hand
WEAPON = Weapon(near=-0.70, reach=1.08, thick=0.022, edges=2, second=0.34)

SKIN = rgb("e8bd9f")
COLOURS = dict(skin=SKIN, hair=rgb("d9b27a"), metal=rgb("d5d9e2"), trim=rgb("d9a24e"), wood=rgb("7a5548"), pale=rgb("f4ecdd"), hide=rgb("8a5b45"),
               navy=rgb("4a5a86"), knit=rgb("c98d52"), glass=Stuff(rgb("7fc7d8"), 0.35, 0.25), **TINTED)


def colours(**more):
    return palette(**(COLOURS | more))


HAIRLINE = [(0, 0.172), (25, 0.170), (45, 0.158), (58, 0.134), (66, 0.108), (74, 0.082), (84, 0.092), (97, 0.108), (112, 0.090), (126, 0.056), (145, 0.040), (180, 0.034)]

## How much of their distance locks keep, and from which height on they rise less as well. With all of it the hair
## looked like a cap that floats, and the owner wanted it closer to the head.
CLOSE, TOP = 0.55, 0.212

## The wind comes from his right: everything in front sweeps over to his left and lifts at the tip.
FRINGE = [ # degrees, height and distance from the head from the root to the tip, then width and shade
    ([(34, 0.206, 0.010), (20, 0.188, 0.030), (-2, 0.158, 0.032), (-24, 0.136, 0.030), (-38, 0.140, 0.046)], 0.0270, 1.02),
    ([(26, 0.210, 0.012), (6, 0.196, 0.034), (-20, 0.168, 0.036), (-44, 0.146, 0.034), (-60, 0.152, 0.054)], 0.0290, 0.97),
    ([(40, 0.200, 0.008), (34, 0.176, 0.024), (20, 0.144, 0.024), (4, 0.120, 0.018), (-8, 0.116, 0.024)], 0.0215, 1.04),
    ([(46, 0.196, 0.008), (48, 0.168, 0.022), (40, 0.130, 0.020), (30, 0.106, 0.018)], 0.0190, 0.97),
    ([(10, 0.214, 0.014), (-14, 0.204, 0.038), (-44, 0.180, 0.040), (-68, 0.160, 0.040), (-84, 0.168, 0.062)], 0.0290, 1.03),
    ([(-14, 0.212, 0.010), (-40, 0.194, 0.030), (-62, 0.156, 0.028), (-74, 0.112, 0.022), (-86, 0.092, 0.038)], 0.0240, 0.98),
    ([(28, 0.212, 0.018), (8, 0.206, 0.044), (-16, 0.190, 0.050), (-34, 0.178, 0.064)], 0.0150, 1.09),
]

## Behind the goggles the hair stands up, and leans over as well.
CROWN = [
    ([(20, 0.226, 0.004), (4, 0.232, 0.034), (-30, 0.232, 0.060), (-62, 0.226, 0.074)], 0.0300, 1.05),
    ([(60, 0.224, 0.004), (72, 0.232, 0.030), (110, 0.238, 0.056), (-170, 0.236, 0.066)], 0.0310, 0.98),
    ([(-30, 0.228, 0.004), (-60, 0.230, 0.032), (-86, 0.222, 0.056), (-104, 0.208, 0.074)], 0.0300, 0.95),
    ([(110, 0.222, 0.004), (128, 0.226, 0.030), (150, 0.216, 0.050), (164, 0.200, 0.066)], 0.0300, 1.03),
    ([(-100, 0.226, 0.004), (-122, 0.226, 0.032), (-140, 0.212, 0.052), (-154, 0.192, 0.066)], 0.0300, 1.00),
    ([(46, 0.222, 0.006), (56, 0.220, 0.034), (72, 0.206, 0.048), (86, 0.186, 0.056)], 0.0280, 0.97),
    ([(150, 0.230, 0.006), (-176, 0.234, 0.030), (-160, 0.226, 0.050), (-150, 0.210, 0.064)], 0.0290, 1.06),
]


def _lock(places, *rest, **more):
    """A lock of his, pressed closer to the head than its places say."""
    return hair.lock([(degrees, TOP + (high - TOP) * CLOSE if high > TOP else high, off * CLOSE) for degrees, high, off in places], *rest, **more)


def windswept():
    """Short, in tufts that all lean the way the wind blows them."""
    form = hair.short(HAIRLINE)
    chance = np.random.default_rng(5)
    layers = [ # height of the roots, how far they fall, how far they stand off, how wide, how many around
        (0.070, 0.070, 0.017, 0.0215, 11), (0.120, 0.088, 0.026, 0.0275, 10), (0.168, 0.096, 0.034, 0.0320, 9), (0.206, 0.082, 0.044, 0.0330, 7)]
    for number, (high, fall, off, width, count) in enumerate(layers):
        for step in range(count):
            degrees = -180 + 360 * (step + 0.5 * (number % 2)) / count + chance.uniform(-9, 9)
            turned = abs((degrees + 180) % 360 - 180)
            if turned < (52 if high > 0.12 else 98 if high > 0.08 else 118): # the fringe, the face, the ears
                continue
            way = 1 if degrees > 0 else -1
            lean = way * 24 * np.interp(turned, [50, 120, 180], [1.0, 0.6, 0.0]) - 20 + chance.uniform(-12, 12) # to the back, and with the wind
            lift, root, long = chance.uniform(0.6, 1.5), high + chance.uniform(-0.012, 0.012), fall * chance.uniform(0.85, 1.2)
            form.merge(_lock([(degrees, root, 0.004), (degrees + lean * 0.3, root - long * 0.26, off * 0.75), (degrees + lean * 0.8, root - long * 0.68, off * 0.95), (degrees + lean * 1.5, root - long * (1.08 - 0.16 * lift), off * 1.35 * lift)],
                                 width * chance.uniform(0.8, 1.15), shade=chance.uniform(0.92, 1.07), steps=9, sharp=0.85, full=0.30))
    for places, width, shade in CROWN:
        form.merge(_lock(places, width, shade=shade, steps=10, sharp=0.85, full=0.40, depth=0.36))
    for places, width, shade in FRINGE:
        form.merge(_lock(places, width, shade=shade, steps=10, sharp=0.55, full=0.38, depth=0.36))
    for side in (-1, 1): # in front of the ears
        for places, width, shade in (([(66, 0.176, 0.006), (75, 0.140, 0.018), (77, 0.098, 0.014), (72, 0.062, 0.016)], 0.0165, 1.02), ([(80, 0.170, 0.006), (90, 0.134, 0.020), (96, 0.102, 0.018), (104, 0.078, 0.030)], 0.0190, 0.96)):
            form.merge(_lock([(degrees * side, *rest) for degrees, *rest in places], width, shade=shade, steps=9, sharp=0.6))
    return Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points)))


## A young man's face: narrow eyes under low, straight, strong brows, no lashes to speak of, a firm jaw.
FACE = FaceLook(
    FacePaint(skin=SKIN, eyes=rgb("3f93a8"), ink=rgb("5a4030"), lips=rgb("c58c74"), blush=0.05, painted_lips=0.0),
    EyeShape(
        upper=((-16.8, -4.4), (-15.0, 0.4), (-10.6, 4.4), (-3.8, 6.4), (4.8, 6.6), (12.0, 5.2), (16.8, 2.2), (18.8, -0.8)),
        lower=((-16.8, -4.4), (-13.4, -7.0), (-7.4, -8.8), (0.5, -9.3), (8.2, -8.6), (14.2, -5.8), (18.8, -0.8)),
        shut=((-16.8, -4.2), (-13.6, -6.0), (-7.4, -7.8), (0.5, -8.4), (8.2, -7.6), (14.0, -5.2), (18.6, -1.6)),
        iris=(9.4, 10.6), lashes=0.52, wing=0.0, points=False),
    BrowShape(line=((-17.0, 15.6), (-8.0, 18.0), (4.0, 20.6), (15.0, 21.4), (25.5, 17.6)), thick=(3.4, 5.4, 5.4, 4.0, 0.4)),
    MouthShape(wide=11.6, corners=1.2), JawShape(broad=0.13, chin=0.22, long=0.0035))


def spear(ribbon):
    return [*spears.winged_spear(AHEAD, BEHIND), *spears.ribbon(ribbon)]


def ribbon_sheet(bulk):
    return spears.ribbon_sheet(bulk, AHEAD - 0.40)
