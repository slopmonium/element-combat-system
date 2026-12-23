"""DRAFT B, the spellbound scholar: waving tails, bare shoulders, a pale full dress to the calves under an open coat with a train, a cape over one shoulder."""
import numpy as np
from characters.isolde_shared import BODY, EYE, colours
from kit.body import standard
from kit.body.skin import HEAD, SPINE, TORSO
from kit.character import Character
from kit.parts import books, cloth, hair, hands, head, legs, robes, tresses, trinkets
from kit.shapes.form import Form, ball
from kit.shapes.piece import Piece

B = BODY.bulk
SKIRT, MANTLE, HAIR = robes.gown_sheet(B), robes.mantle_sheet(B, reach=0.50), tresses.sheet(0.74, width=0.135, spread=1.25)
HAIRLINE = [(0, 0.180), (25, 0.178), (45, 0.164), (58, 0.138), (66, 0.105), (74, 0.075), (84, 0.090), (97, 0.112), (112, 0.095), (126, 0.055), (145, 0.036), (180, 0.026)]
KNOT = (0.0, 0.196, 0.106)


def _hair():
    form = hair.scalp(HAIRLINE, KNOT)
    fringe = [ # swept from a parting on her left, longest over her right eye's side
        ([(-14, 0.231, 0.004), (4, 0.216, 0.024), (30, 0.174, 0.027), (52, 0.104, 0.013)], 0.0250, 1.00),
        ([(-15, 0.232, 0.006), (-3, 0.214, 0.028), (15, 0.172, 0.029), (31, 0.098, 0.013)], 0.0240, 1.05),
        ([(-16, 0.232, 0.007), (-9, 0.212, 0.029), (2, 0.170, 0.029), (12, 0.106, 0.013)], 0.0205, 0.96),
        ([(-17, 0.232, 0.006), (-17, 0.211, 0.028), (-10, 0.170, 0.027), (-4, 0.120, 0.013)], 0.0150, 1.05),
        ([(-18, 0.231, 0.005), (-30, 0.211, 0.026), (-37, 0.170, 0.026), (-33, 0.114, 0.013)], 0.0215, 0.97),
        ([(-19, 0.230, 0.003), (-42, 0.209, 0.022), (-53, 0.162, 0.025), (-52, 0.094, 0.013)], 0.0235, 1.03),
        ([(-16, 0.233, 0.010), (0, 0.216, 0.034), (22, 0.176, 0.034), (24, 0.128, 0.019)], 0.0090, 1.12),
    ]
    for places, width, shade in fringe:
        form.merge(hair.lock(places, width, shade=shade, steps=10))
    for side in (-1, 1): # curling in under the jaw
        form.merge(tresses.strand([(50 * side, 0.222, 0.002), (70 * side, 0.180, 0.022), (74 * side, 0.100, 0.022), (66 * side, 0.030, 0.024), (64 * side, -0.040, 0.026), (50 * side, -0.085, 0.012)], 0.0205, shade=1.02, steps=14, full=0.45))
        form.merge(tresses.strand([(62 * side, 0.214, 0.000), (82 * side, 0.160, 0.018), (82 * side, 0.080, 0.020), (76 * side, 0.010, 0.022), (80 * side, -0.050, 0.030)], 0.0160, "inner", shade=0.98, steps=12, full=0.45))
    form.merge(hair.lock([(-20, 0.230, 0.002), (-10, 0.262, 0.020), (30, 0.268, 0.034)], 0.0075, shade=1.05, steps=7))
    fall = Form()
    for degrees, top, tip, width, out, shade, stuff, wave in (
        (104, 0.120, -0.34, 0.030, 0.010, 0.94, "hair", 5), (126, 0.130, -0.42, 0.034, 0.012, 1.02, "hair", -6), (148, 0.135, -0.38, 0.036, 0.012, 0.95, "hair", 6), (170, 0.140, -0.46, 0.036, 0.013, 1.03, "hair", -5),
        (192, 0.140, -0.41, 0.036, 0.013, 0.95, "hair", 6), (214, 0.135, -0.46, 0.036, 0.012, 1.02, "hair", -6), (236, 0.130, -0.39, 0.034, 0.012, 0.95, "hair", 6), (258, 0.120, -0.35, 0.030, 0.010, 1.02, "hair", -5),
        (115, 0.080, -0.44, 0.030, 0.002, 0.95, "inner", 5), (140, 0.080, -0.50, 0.032, 0.002, 1.0, "inner", -5), (180, 0.080, -0.54, 0.032, 0.002, 0.95, "inner", 5), (205, 0.080, -0.50, 0.032, 0.002, 1.0, "inner", -5), (245, 0.080, -0.45, 0.030, 0.002, 0.95, "inner", 5)):
        near = 180 + (degrees - 180) * 0.72
        fall.merge(tresses.strand([(degrees, top, 0.002), (degrees, 0.055, out + 0.006), (degrees, -0.060, out + 0.024), (near, -0.22, out + 0.052), (near, tip * 0.8, out + 0.056), (near, tip, out + 0.062)], width, stuff, shade=shade, steps=16, full=0.40, wave=wave, depth=0.38))
    knot = np.array(KNOT)
    # Two tails from high at the back, wide apart, waving down to the thighs.
    for side in (-1, 1):
        for shift, tip, width, out, shade, stuff, seed in ((0, -0.72, 0.040, 0.050, 1.0, "hair", 0.0), (9, -0.62, 0.030, 0.062, 1.06, "hair", 0.8), (-11, -0.66, 0.030, 0.052, 0.95, "hair", 1.6), (-3, -0.76, 0.026, 0.036, 1.0, "inner", 0.4), (16, -0.52, 0.020, 0.054, 0.98, "inner", 1.2)):
            at = 180 - side * (70 + shift)
            fall.merge(tresses.strand([(180 - side * 20, 0.196, 0.004), (180 - side * 46, 0.222, 0.046), (at, 0.140, 0.074), (at, 0.000, out + 0.044), (at + side * 6, -0.18, out + 0.056), (at + side * 14, -0.40, out + 0.056), (at + side * 18, tip, out + 0.062)], width, stuff, shade=shade, steps=20, full=0.45, wave=7 * side, turns=1.3, seed=seed, depth=0.42))
    dress = Form()
    for side in (-1, 1):
        dress.merge(trinkets.bow(knot + (0.040 * side, 0.006, 0.006), (0.42 * side, 0.15, 1), 0.055, 0.017, tails=0.11))
    dress.merge(trinkets.quill(knot + (-0.030, 0.030, 0.012), (-0.80, 0.68, 0.16), (-0.1, 0.0, 1), 0.200, 0.027), ball(0.012, "trim", knot + (0, 0.004, 0.020), (1, 1, 0.6), 8, 5), ball(0.0075, "glow", knot + (0, 0.004, 0.027), (1, 1, 0.6), 8, 5))
    return [Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points))), tresses.falling(fall, HAIR), Piece(head.placed(dress), "head", HEAD)]


def _neckline(degrees):
    """High in the neck in front and behind, with bare shoulders."""
    turned = np.abs((np.asarray(degrees, float) + 180) % 360 - 180)
    return np.interp(turned, [0, 20, 40, 62, 90, 125, 150, 180], [0.448, 0.440, 0.395, 0.350, 0.335, 0.345, 0.385, 0.400])


def _bodice(degrees, height):
    if height > float(_neckline(degrees)) - 0.012:
        return "trim"
    front = abs(degrees)
    if front < 17 - 22 * max(0.0, 0.25 - height):
        return "pale"
    if front < 19.5 - 22 * max(0.0, 0.25 - height):
        return "trim"
    return "cloth"


def pieces():
    outline = standard.trunk(B)
    behind = lambda d: 0.5 - 0.5 * np.cos(np.radians(d))
    bare, plain = robes.bodice(outline, "skin", out=0.001, low=0.15, top=0.452)
    surface, pattern = robes.bodice(outline, _bodice, out=0.009, top=_neckline)
    bits = Form()
    for step in range(4):
        at = surface(np.array([0.0]), np.array([0.40 + step * 0.13]))[0]
        bits.merge(ball(0.0075, "trim", at + (0, 0, -0.002), (1, 1, 0.6), 8, 4))
    belt = Form()
    belt.merge(trinkets.chain([(0.112, 0.070, -0.060), (0.150, 0.000, -0.070), (0.130, -0.050, -0.120), (0.055, 0.045, -0.112)]), trinkets.key((0.100, 0.055, -0.095), 0.13, (0.5, 0, -1)))
    return [
        *head.head(), *head.neck(), *_hair(), *hands.hands(B),
        *legs.stockings(B, (-0.255, "pale", "accent"), (-0.350, "stocking", "trim")), *legs.heels(B, tall=0.10, stuff="under"),
        *robes.worn(bare, plain), *robes.worn(surface, pattern, 0.004, "cloth"), Piece(bits, "torso", SPINE), *robes.collar("cloth"), *cloth.sash(B, "accent"), Piece(belt, "hips", SPINE),
        *robes.arms(B, lambda _d, h: "skin" if h > -0.150 else "trim" if h > -0.168 else "cloth"), *robes.wide_sleeves(B, inside="pale", length=0.265, drop=0.14, wide=0.128),
        *robes.gown(B, SKIRT, lambda d: -0.50 - 0.04 * behind(d), start=180, end=540, stuff="pale", inside="lining", band="accent", flare=1.0, out=-0.012),
        *robes.gown(B, SKIRT, lambda d: -0.46 - 0.27 * behind(d) ** 0.8, start=lambda v: 34 + 40 * v**0.8, end=lambda v: 326 - 40 * v**0.8, inside="lining", band="accent", flare=1.12, out=0.016),
        *robes.mantle(B, MANTLE, lambda d: 0.02 - 0.16 * np.exp(-((d - 250) / 50.0) ** 2), start=lambda v: 196 - 10 * v, end=lambda v: 350 - 38 * v**1.2, folds=15),
        *robes.brooch((-0.012, 0.448, -0.092), 0.022, 0.09), *books.tome(),
    ]


CHARACTER = Character(body=BODY, palette=colours(), pieces=pieces, sheets=[SKIRT, MANTLE, HAIR])
