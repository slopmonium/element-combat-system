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

WEAPON = Weapon(near=-0.115, reach=0.63, thick=0.05, edges=2)

SKIN = rgb("b58a78")
COLOURS = dict(skin=SKIN, hair=rgb("d6c9d3"), metal=rgb("d9ccbc"), trim=rgb("dca655"), iron=Stuff(rgb("8d7f88"), 0.45, 0.4), fire=Stuff(rgb("ffc062"), glow=1.0),
               wood=rgb("a26d4d"), pale=rgb("f2e6d4"), hide=rgb("7d5548"), fur=rgb("f6ece2"), **TINTED)


def colours(**more):
    return palette(**(COLOURS | more))


HAIRLINE = [(0, 0.166), (25, 0.164), (45, 0.152), (58, 0.130), (66, 0.105), (74, 0.075), (84, 0.090), (97, 0.112), (112, 0.095), (126, 0.055), (145, 0.036), (180, 0.026)]
GATHERED = (0.0, 0.122, 0.116) ## where her hair is combed to, below the wreath
## The braid's way from the nape over the hood and down her back, in heads' measures.
DOWN_HER_BACK = [(0, 0.062, 0.098), (0, 0.005, 0.134), (0, -0.070, 0.188), (0, -0.170, 0.222), (0, -0.280, 0.228), (0, -0.390, 0.222), (0, -0.490, 0.212)]
BRAID = tresses.tail_sheet(DOWN_HER_BACK)

## One smooth sweep from a parting on her left, whose tips flick out past the temple. It lies close to the head.
FRINGE = [ # degrees, height and distance from the head from the root to the tip, then width and shade
    ([(-10, 0.212, 0.006), (20, 0.208, 0.016), (50, 0.174, 0.017), (72, 0.124, 0.015), (88, 0.108, 0.018)], 0.0310, 1.02),
    ([(-16, 0.211, 0.007), (8, 0.208, 0.017), (36, 0.170, 0.018), (62, 0.114, 0.016), (79, 0.097, 0.026), (90, 0.106, 0.042)], 0.0290, 0.98),
    ([(-20, 0.210, 0.007), (-4, 0.206, 0.018), (22, 0.162, 0.018), (48, 0.108, 0.015), (68, 0.089, 0.017), (81, 0.094, 0.038)], 0.0290, 1.03),
    ([(-24, 0.209, 0.007), (-14, 0.201, 0.017), (6, 0.157, 0.018), (32, 0.112, 0.014), (56, 0.095, 0.015)], 0.0270, 0.98),
    ([(-27, 0.207, 0.007), (-22, 0.195, 0.016), (-7, 0.155, 0.016), (16, 0.120, 0.013), (42, 0.103, 0.013)], 0.0220, 1.03),
    ([(-20, 0.210, 0.008), (-28, 0.198, 0.017), (-41, 0.150, 0.017), (-54, 0.088, 0.014), (-62, 0.016, 0.017)], 0.0270, 1.00),
    ([(-18, 0.211, 0.006), (-42, 0.199, 0.016), (-60, 0.156, 0.016), (-71, 0.088, 0.015), (-76, 0.010, 0.019)], 0.0280, 1.04),
    ([(-18, 0.212, 0.010), (2, 0.211, 0.020), (30, 0.176, 0.021), (58, 0.121, 0.018), (78, 0.105, 0.034)], 0.0075, 1.09),
]


def crown():
    """Combed back to the nape, a fringe, and long pieces in front of the ears."""
    form = hair.scalp(HAIRLINE, GATHERED)
    form.merge(ball(0.020, "hair", np.array(GATHERED) - (0, 0.004, 0.006), (1.1, 1, 0.6), 10, 6, 0.96))
    for places, width, shade in FRINGE:
        form.merge(hair.lock(places, width, shade=shade, steps=10, sharp=0.55, depth=0.30))
    for side in (-1, 1):
        for places, width, shade in (
            ([(60, 0.200, 0.006), (74, 0.168, 0.014), (77, 0.090, 0.012), (71, 0.020, 0.018), (74, -0.038, 0.034)], 0.0200, 1.02),
            ([(72, 0.186, 0.002), (86, 0.140, 0.012), (86, 0.070, 0.012), (80, 0.030, 0.022), (88, -0.008, 0.042)], 0.0150, 0.95)):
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


def braid():
    """A thick one down her back, tied with a ribbon."""
    path = [np.array(place, float) for place in DOWN_HER_BACK]
    form = braids.braid(path, lambda _p: (0, 0.1, 1), 0.052, 12, taper=lambda share: np.interp(share, [0, 0.10, 0.45, 1], [0.62, 0.92, 1.0, 0.58]), steps=9)
    form.merge(ball(0.034, "hair", path[0] + (0, 0.004, -0.004), (1, 1, 0.6), 10, 6, 0.92)) # where it begins
    end = path[-1]
    for aside, back, long, width, shade in ((0.000, 0.004, 0.140, 0.026, 1.0), (0.022, 0.000, 0.115, 0.019, 0.94), (-0.022, 0.002, 0.120, 0.019, 1.05), (0.010, 0.016, 0.100, 0.015, 1.08), (-0.010, -0.012, 0.105, 0.017, 0.92)):
        form.merge(hair.tuft([end + (0, 0.010, 0), end + (aside * 1.3, -long * 0.45, back * 1.6), end + (aside * 0.9, -long, back)], width, lambda _p: (0, 0.1, 1), shade=shade, steps=8, start=0.45, full=0.40))
    tie, turn = Form(), np.linspace(0, 2 * np.pi, 13)[:-1]
    for step, (stuff, thick) in enumerate((("accent", 0.0095), ("trim", 0.0055), ("accent", 0.0095))):
        ring = end + (0, 0.014 - 0.013 * step, 0) + np.stack([np.cos(turn) * 0.0225, 0 * turn, np.sin(turn) * 0.0195], axis=-1)
        tie.merge(sweep(ring, thick, stuff, (0, 1, 0), 1.0, loop=True))
    return [tresses.falling(form, BRAID), Piece(head.placed(tie), "head", tresses.hanging(BRAID))]


def hair_and_braids():
    return [crown(), wreath(), *braid()]


## Warm and unhurried: round lids that sink toward the outer corner, soft brows, and a mouth about to smile.
FACE = FaceLook(
    FacePaint(skin=SKIN, eyes=rgb("d58a3a"), ink=rgb("3a2430"), lips=rgb("9c4d44"), blush=0.24, painted_lips=0.38),
    EyeShape(
        upper=((-18.2, -5.4), (-16.0, 1.4), (-11.2, 7.6), (-4.0, 11.0), (4.8, 11.2), (12.6, 8.2), (17.6, 3.2), (20.2, -1.6)),
        lower=((-18.2, -5.4), (-14.6, -9.4), (-8.0, -12.4), (0.5, -13.4), (8.6, -12.6), (15.0, -8.8), (20.2, -1.6)),
        iris=(12.0, 14.4), lashes=1.05, wing=0.95),
    BrowShape(line=((-17.5, 29.4), (-8.0, 31.8), (4.0, 32.6), (15.0, 30.6), (25.0, 25.0)), thick=(1.6, 3.2, 3.6, 2.4, 0.0)),
    MouthShape(wide=9.8, corners=1.0))
