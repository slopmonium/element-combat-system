"""Isolde, archivist of the Veil: straight hair to her hips, a wide mantle and a long full dress
over a pale one, a key at her hip and a book that floats beside her when she casts."""
import numpy as np

from kit.body import standard
from kit.body.body import Body
from kit.body.skin import HEAD, SPINE, TORSO
from kit.character import Character
from kit.face.look import BrowShape, EyeShape, FaceLook, FacePaint, MouthShape
from kit.parts import armour, books, cloth, figure, hair, head, legs, robes, tresses, trinkets
from kit.shapes.form import Form, ball
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece
from settings import TINTED

BODY = Body(bulk=0.92, size=0.985, head=1.0, thigh=1.03, shin=1.05, hand=0.95)


def _lid(way):
    outer = [(np.cos(a) * 1.0, way * np.sin(a) * 0.52) for a in np.linspace(0, np.pi, 15)]
    inner = [(np.cos(a) * 0.80, way * np.sin(a) * 0.38) for a in np.linspace(np.pi, 0, 15)]
    return [(x, y + 0.10) for x, y in outer + inner]


## The eye of the Veil, y up.
EYE = [_lid(1), _lid(-1), [(np.cos(a) * 0.24, 0.10 + np.sin(a) * 0.24) for a in np.linspace(0, 2 * np.pi, 13)[:-1]]] + [[(x - 0.06, -0.52), (x + 0.06, -0.52), (x + 0.06, low), (x - 0.06, low)] for x, low in ((-0.44, -0.80), (0.0, -0.96), (0.44, -0.80))]


PALETTE = palette(skin=rgb("f0cdbf"), hair=rgb("62548f"), cloth=rgb("6153a0"), under=rgb("3a3260"), metal=rgb("d8d0ea"), trim=rgb("dcb872"),
                   pale=rgb("e2daf0"), stocking=rgb("453c72"), page=rgb("f4ead2"), ink=rgb("8d7f9c"), inner=rgb("9a88d2"), **TINTED)

B = BODY.bulk
SKIRT, MANTLE, HAIR = robes.gown_sheet(B, columns=14), robes.mantle_sheet(B), tresses.sheet(0.68)
HAIRLINE = [(0, 0.180), (25, 0.178), (45, 0.164), (58, 0.138), (66, 0.105), (74, 0.075), (84, 0.090), (97, 0.112), (112, 0.095), (126, 0.055), (145, 0.036), (180, 0.026)]
KNOT = (0.0, 0.176, 0.112)
FLARE = 1.12


def _hair():
    form = hair.scalp(HAIRLINE, KNOT)
    # A straight fringe, cut in pieces of different widths.
    for degrees, tip, width, shade in ((-52, 0.108, 0.0215, 0.97), (-33, 0.119, 0.0250, 1.03), (-13, 0.123, 0.0215, 0.98), (4, 0.119, 0.0190, 1.04), (20, 0.124, 0.0230, 0.97), (38, 0.117, 0.0215, 1.03), (54, 0.107, 0.0200, 0.97)):
        root = degrees * 0.45
        form.merge(hair.lock([(root, 0.232, 0.004), (degrees * 0.85, 0.212, 0.022), (degrees, 0.170, 0.026), (degrees * 1.01, tip - 0.004, 0.015)], width * 1.10, shade=shade, steps=11, full=0.93, sharp=0.22, depth=0.30))
    for degrees, tip, width in ((-23, 0.112, 0.0075), (-4, 0.128, 0.007), (12, 0.110, 0.0085), (29, 0.127, 0.007), (-43, 0.108, 0.008)):
        form.merge(hair.lock([(degrees * 0.5, 0.232, 0.008), (degrees * 0.9, 0.212, 0.028), (degrees, 0.172, 0.031), (degrees * 0.98, tip, 0.018)], width, shade=1.08, steps=8))
    # Cheek pieces, cut off at the jaw.
    for side in (-1, 1):
        form.merge(hair.lock([(40 * side, 0.226, 0.004), (62 * side, 0.196, 0.022), (68 * side, 0.120, 0.024), (66 * side, 0.050, 0.020), (64 * side, -0.004, 0.017)], 0.0235, shade=1.0, steps=11, full=0.90, sharp=0.32, depth=0.36))
        form.merge(hair.lock([(52 * side, 0.220, 0.002), (76 * side, 0.186, 0.018), (80 * side, 0.110, 0.021), (78 * side, 0.040, 0.018), (75 * side, -0.016, 0.015)], 0.0190, shade=0.93, steps=11, full=0.90, sharp=0.32, depth=0.36))
    fall = Form()
    for degrees, top, tip, width, out, shade, stuff in (
        (98, 0.130, -0.60, 0.030, 0.012, 0.92, "hair"), (118, 0.135, -0.66, 0.034, 0.016, 1.02, "hair"), (138, 0.140, -0.63, 0.036, 0.016, 0.95, "hair"), (158, 0.140, -0.69, 0.036, 0.018, 1.03, "hair"), (178, 0.140, -0.66, 0.036, 0.016, 0.96, "hair"),
        (198, 0.140, -0.70, 0.036, 0.018, 1.02, "hair"), (218, 0.140, -0.64, 0.036, 0.016, 0.94, "hair"), (240, 0.135, -0.67, 0.034, 0.016, 1.01, "hair"), (262, 0.130, -0.59, 0.030, 0.012, 0.95, "hair"),
        (108, 0.090, -0.67, 0.032, 0.000, 0.95, "inner"), (130, 0.090, -0.70, 0.034, 0.002, 1.0, "inner"), (150, 0.090, -0.66, 0.034, 0.000, 0.95, "inner"), (188, 0.090, -0.71, 0.034, 0.002, 1.0, "inner"), (210, 0.090, -0.69, 0.034, 0.000, 0.95, "inner"), (230, 0.090, -0.71, 0.034, 0.002, 1.0, "inner"), (252, 0.090, -0.65, 0.032, 0.000, 0.95, "inner"),
        (170, 0.150, -0.44, 0.022, 0.030, 1.08, "hair"), (192, 0.152, -0.50, 0.024, 0.031, 0.98, "hair"), (128, 0.140, -0.40, 0.016, 0.027, 1.08, "hair"), (232, 0.140, -0.46, 0.017, 0.027, 1.06, "hair")):
        near = 180 + (degrees - 180) * 0.93
        fall.merge(tresses.strand([(degrees, top, 0.004), (degrees, 0.060, out + 0.006), (degrees, -0.060, out + 0.022), (near, -0.24, out + 0.050), (near, -0.45, out + 0.055), (near, tip, out + 0.050)], width, stuff, shade=shade, steps=16, full=0.55, sharp=0.55, depth=0.36))
    for side in (-1, 1): # in front of the shoulders
        fall.merge(tresses.strand([(84 * side, 0.120, 0.006), (74 * side, 0.040, 0.014), (56 * side, -0.080, 0.036), (44 * side, -0.200, 0.075), (40 * side, -0.330 - 0.03 * side, 0.072)], 0.0190, shade=1.02, steps=13, full=0.5, sharp=0.6))
        fall.merge(tresses.strand([(88 * side, 0.110, 0.004), (80 * side, 0.030, 0.012), (64 * side, -0.080, 0.030), (52 * side, -0.200, 0.066), (47 * side, -0.390 + 0.03 * side, 0.064)], 0.0150, "inner", shade=0.98, steps=13, full=0.5, sharp=0.6))
    knot = np.array(KNOT) + (0, 0.0, 0.010)
    dress = trinkets.bow(knot + (0, -0.004, 0.010), (0, 0.10, 1), 0.075, 0.021, tails=0.16)
    dress.merge(trinkets.quill(knot + (0.052, 0.034, 0.008), (0.86, 0.62, 0.10), (0.1, 0.0, 1), 0.215, 0.030), ball(0.013, "trim", knot + (0, -0.004, 0.030), (1, 1, 0.6), 8, 5), ball(0.008, "glow", knot + (0, -0.004, 0.038), (1, 1, 0.6), 8, 5))
    return [Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points))), tresses.falling(fall, HAIR), Piece(head.placed(dress), "head", HEAD)]


def _bodice(degrees, height):
    front = abs(degrees)
    if front < 7:
        return "pale" if height > 0.10 else "cloth"
    if front < 9.2 and height > 0.10:
        return "trim"
    return "cloth"


def _hem(degrees):
    """Sweeps down toward the back, in one curve."""
    return -0.53 - 0.19 * (0.5 - 0.5 * np.cos(np.radians(degrees))) ** 0.8


STOCKINGS = legs.Stockings(-0.265, thigh=0.5)


def _worn(place):
    """What the body is dressed in, or None where nobody sees it."""
    if place.part == "leg":
        return STOCKINGS.made(place.along)
    if place.part == "trunk":
        return "under" if place.along < 0 else None
    return None if place.part == "arm" and place.along > -0.40 else "skin"


def pieces():
    outline = standard.trunk(B)
    surface, pattern = robes.bodice(outline, _bodice)
    bits = Form()
    for step in range(5): # lacing over the pale front
        at = surface(np.array([0.0]), np.array([0.42 + step * 0.105]))[0]
        bits.merge(ball(0.0075, "trim", at + (0, 0, -0.002), (1, 1, 0.6), 8, 4))
    belt = Form()
    belt.merge(trinkets.chain([(0.112, 0.070, -0.060), (0.150, 0.000, -0.070), (0.130, -0.050, -0.120), (0.055, 0.045, -0.112)]), trinkets.key((0.100, 0.055, -0.095), 0.13, (0.5, 0, -1)))
    return [
        *_hair(), *figure.body(B, _worn, ("open", "open"), ease=STOCKINGS.ease, borders=STOCKINGS.borders),
        *legs.heels(B, stuff="under"),
        *robes.worn(B, surface, pattern), Piece(bits, "torso", figure.on_trunk(B)), *robes.collar(), *cloth.sash(B, "accent", out=0.009), Piece(belt, "hips", SPINE),
        *armour.sleeves(B, shoulder=0.72), *robes.wide_sleeves(B, inside="pale"),
        *robes.gown(B, SKIRT, lambda d: _hem(d), start=180, end=540, band="accent", flare=FLARE, out=0.007),
        *robes.gown(B, SKIRT, lambda d: _hem(d) - 0.075, start=180, end=540, stuff="pale", inside="pale", flare=FLARE, out=-0.009),
        *robes.mantle(B, MANTLE, lambda d: 0.17 - 0.11 * (0.5 - 0.5 * np.cos(np.radians(d))) - 0.05 * np.cos(np.radians(d - 270)), start=lambda v: 5 + 26 * v**1.4, end=lambda v: 355 - 22 * v**1.4, inside="cloth", emblem=EYE, out=0.008),
        *robes.brooch((0, 0.452, -0.092), 0.022, 0.10), *books.tome(),
    ]


## Cool and a little sleepy: heavy lids that rise toward the outer corner, and thin high brows.
FACE = FaceLook(
    FacePaint(skin=rgb("f0cdbf"), eyes=rgb("8c62d8"), blush=0.24, painted_lips=0.42),
    EyeShape(
        upper=((-18.4, -6.2), (-16.0, -0.2), (-11.0, 4.8), (-3.6, 7.8), (5.0, 8.8), (13.0, 8.0), (18.4, 5.4), (21.2, 2.8)),
        lower=((-18.4, -6.2), (-14.4, -9.8), (-7.6, -12.4), (0.8, -13.0), (9.0, -11.4), (15.8, -6.4), (21.2, 2.8)),
        shut=((-18.4, -6.0), (-14.6, -8.8), (-8.0, -11.0), (0.5, -11.6), (8.8, -9.8), (15.4, -5.4), (21.0, 0.8)),
        iris=(11.6, 14.0), lashes=1.05, wing=1.15),
    BrowShape(line=((-16.5, 25.6), (-7.0, 27.6), (4.0, 29.4), (15.0, 30.0), (25.5, 27.6)), thick=(0.8, 2.0, 2.3, 1.7, 0.0)),
    MouthShape(wide=8.6, corners=0.25))

CHARACTER = Character(body=BODY, palette=PALETTE, pieces=pieces, modelled_face=FACE, sheets=[SKIRT, MANTLE, HAIR], companion=books.COMPANION, open_hands=True)
