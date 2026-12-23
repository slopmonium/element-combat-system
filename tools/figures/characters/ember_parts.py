"""What both drafts of Ember share: her build, face, hair, hammer and colours."""
import numpy as np

from kit.body.body import Body
from kit.body.skin import HEAD, hanging
from kit.body.weapon import Weapon
from kit.face.look import BrowShape, EyeShape, FaceLook, FacePaint, MouthShape
from kit.parts import cloth, hair, head
from kit.shapes.form import Form, ball, sweep
from kit.shapes.paint import Stuff, palette, rgb
from kit.shapes.piece import Piece
from settings import TINTED

BODY = Body(bulk=1.03, size=0.99, head=1.0, shoulders=1.03, thigh=1.03, shin=1.04, hand=1.06)
WEAPON = Weapon(near=-0.31, reach=1.04, thick=0.03, edges=1, second=0.22)

FIRE = Stuff(rgb("ff7a24"), glow=1.0)
SKIN = rgb("bb8167")
COLOURS = dict(skin=SKIN, hair=Stuff(rgb("5d4754"), second=Stuff(rgb("ff6a26"), glow=0.8)), metal=rgb("cfc6c8"), trim=rgb("dca04a"),
               iron=Stuff(rgb("86798a"), 0.45, 0.4), fire=FIRE, wood=rgb("8a5b42"), pale=rgb("ece0cf"), hide=rgb("8f5f4c"), **TINTED)


def colours(**more):
    return palette(**(COLOURS | more))


## The torch of src/visuals/emblem/emblem_glyph.gd, y up.
TORCH = [
    [(0.06, 0.98), (0.20, 0.62), (0.46, 0.36), (0.44, 0.02), (0.22, -0.18), (-0.22, -0.18), (-0.44, 0.04), (-0.40, 0.38), (-0.20, 0.50), (-0.10, 0.74)],
    [(-0.34, -0.28), (0.34, -0.28), (0.12, -0.52), (0.08, -0.96), (-0.08, -0.96), (-0.12, -0.52)],
]

HAIRLINE = [(0, 0.180), (25, 0.178), (45, 0.164), (58, 0.138), (66, 0.105), (74, 0.075), (84, 0.090), (97, 0.112), (112, 0.095), (126, 0.055), (145, 0.036), (180, 0.026)]
KNOT = np.array([0.0, 0.226, 0.078])
TAIL = cloth.ribbon_sheet(places=((0.200, 0.075, 0.185), (0.110, 0.088, 0.205), (0.020, 0.092, 0.205), (-0.070, 0.092, 0.195), (-0.175, 0.092, 0.180)), columns=(125.0, 180.0, 235.0))

FRINGE = [ # degrees, height and distance from the head from the root to the tip, then width, shade, and where the colour turns
    ([(16, 0.230, 0.006), (34, 0.226, 0.034), (50, 0.180, 0.038), (56, 0.108, 0.016)], 0.0270, 1.00, (0.66, 1.12)),
    ([(12, 0.232, 0.008), (20, 0.226, 0.040), (31, 0.178, 0.040), (39, 0.112, 0.016)], 0.0255, 1.06, (0.70, 1.18)),
    ([(8, 0.233, 0.008), (6, 0.226, 0.042), (14, 0.176, 0.040), (23, 0.124, 0.016)], 0.0215, 0.95, (0.72, 1.20)),
    ([(5, 0.233, 0.008), (-8, 0.228, 0.042), (-7, 0.176, 0.041), (3, 0.104, 0.014)], 0.0235, 1.04, (0.66, 1.12)),
    ([(3, 0.232, 0.007), (-22, 0.226, 0.038), (-28, 0.178, 0.040), (-20, 0.118, 0.016)], 0.0245, 0.97, (0.70, 1.18)),
    ([(0, 0.231, 0.006), (-36, 0.224, 0.034), (-47, 0.176, 0.038), (-42, 0.106, 0.016)], 0.0265, 1.04, (0.68, 1.12)),
    ([(-2, 0.229, 0.004), (-50, 0.218, 0.028), (-63, 0.164, 0.034), (-62, 0.082, 0.016)], 0.0250, 0.98, (0.60, 1.05)),
    ([(24, 0.228, 0.004), (54, 0.218, 0.028), (67, 0.160, 0.034), (69, 0.076, 0.016)], 0.0250, 0.98, (0.60, 1.05)),
    ([(7, 0.233, 0.012), (-14, 0.234, 0.050), (-19, 0.186, 0.050), (-10, 0.134, 0.024)], 0.0095, 1.14, (0.45, 1.00)),
    ([(12, 0.233, 0.012), (30, 0.233, 0.046), (42, 0.184, 0.048), (46, 0.130, 0.024)], 0.0090, 1.14, (0.45, 1.00)),
]


def crown():
    """The scalp combed up to the knot, a choppy fringe and long pieces before the ears."""
    form = hair.scalp(HAIRLINE, KNOT)
    for places, width, shade, tips in FRINGE:
        form.merge(hair.lock(places, width, shade=shade, steps=10, tips=tips, sharp=0.62))
    for side in (-1, 1):
        for places, width, shade in (
            ([(62, 0.210, 0.006), (78, 0.180, 0.030), (77, 0.090, 0.026), (68, 0.010, 0.026), (58, -0.066, 0.024)], 0.0200, 1.03),
            ([(74, 0.196, 0.004), (88, 0.150, 0.024), (86, 0.070, 0.022), (80, 0.005, 0.026), (84, -0.036, 0.036)], 0.0175, 0.94)):
            form.merge(hair.lock([(degrees * side, *rest) for degrees, *rest in places], width, shade=shade, steps=12, full=0.42, tips=(0.45, 0.98)))
        # Swept up over the temples and the back of the head.
        for degrees, low, width, shade in ((96, 0.120, 0.024, 1.04), (120, 0.082, 0.026, 0.96), (146, 0.048, 0.027, 1.03)):
            form.merge(hair.lock([(degrees * side, low, 0.003), ((degrees + 8) * side, low + 0.060, 0.013), ((degrees + 22) * side, 0.196, 0.016), ((degrees + 44) * side, 0.226, 0.004)], width, shade=shade, steps=9, full=0.40, sharp=0.35, depth=0.30))
        form.merge(hair.lock([(150 * side, 0.044, 0.002), (158 * side, 0.008, 0.012), (150 * side, -0.034, 0.010)], 0.0110, shade=0.96, steps=7, tips=(0.3, 1.0)))
    form.merge(hair.lock([(172, 0.032, 0.002), (178, -0.008, 0.012), (186, -0.040, 0.008)], 0.0100, shade=1.02, steps=7, tips=(0.3, 1.0)))
    return Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points)))


def tail():
    """Bursts out of the knot in all directions and falls to the shoulders, in thick uneven ends."""
    form, chance = Form(), np.random.default_rng(7)
    layers = ( # how many, how far they fan out, how high they rise, how far out they hang, down to where, how wide
        (4, 44, 0.040, 0.088, -0.165, 0.040), (5, 58, 0.066, 0.122, -0.125, 0.038), (5, 74, 0.090, 0.152, -0.035, 0.034), (4, 62, 0.108, 0.166, 0.055, 0.027))
    for layer, (count, fan, rise, out, low, width) in enumerate(layers):
        for number in range(count):
            share = (number + 0.5) / count * 2 - 1
            turn = np.radians(share * fan + chance.uniform(-7, 7))
            way = np.array([np.sin(turn), 0.0, np.cos(turn)])
            reach, up, end = out * chance.uniform(0.90, 1.12), rise * chance.uniform(0.85, 1.15), low + chance.uniform(-0.060, 0.050) + 0.05 * abs(share)
            path = [KNOT, KNOT + way * reach * 0.40 + (0, up, 0), KNOT + way * reach * 0.95 + (0, up * 0.55, 0), KNOT + way * reach * 1.12 + (0, (end - KNOT[1]) * 0.45, 0),
                    KNOT + way * reach * 1.00 + (0, (end - KNOT[1]) * 0.80, 0), KNOT + way * reach * (1.22 if number % 2 else 0.96) + (0, end - KNOT[1], 0)]
            form.merge(hair.tuft(path, width * chance.uniform(0.86, 1.14), _off_the_tail, shade=0.94 + 0.035 * ((number * 2 + layer) % 4), steps=15, start=0.38, full=0.50, sharp=0.62, depth=0.46, tips=(0.42 + chance.uniform(-0.05, 0.07), 0.96)))
    for turn, up, long in ((-38, 0.150, 0.075), (12, 0.168, 0.085), (48, 0.140, 0.080)): # a few that stand up
        way = np.array([np.sin(np.radians(turn)), 0.0, np.cos(np.radians(turn))])
        form.merge(hair.tuft([KNOT, KNOT + way * long * 0.35 + (0, up * 0.62, 0), KNOT + way * long + (0, up * 0.95, 0), KNOT + way * long * 1.7 + (0, up * 0.86, 0)], 0.0165, _off_the_tail, steps=9, shade=1.08, start=0.5, full=0.4, tips=(0.35, 0.95)))
    return Piece(head.placed(form), "head", hanging(TAIL), rounded=lambda points: _round_tail(head.unplaced(points)))


MIDDLE_OF_TAIL = np.array([0.0, 0.10, 0.150])


def _off_the_tail(point):
    away = (point - MIDDLE_OF_TAIL) * (1, 0.35, 1)
    return away / max(np.linalg.norm(away), 1e-9)


def _round_tail(points):
    way = (points - MIDDLE_OF_TAIL) * (1, 0.45, 1)
    return way / np.maximum(np.linalg.norm(way, axis=1, keepdims=True), 1e-9)


def tie():
    """A cord wound around the knot."""
    form, facing = Form(), np.array([0.0, 0.75, 0.66])
    side, other = np.array([1.0, 0, 0]), np.array([0.0, 0.66, -0.75])
    turn = np.linspace(0, 2 * np.pi, 17)[:-1]
    for step, (stuff, wide, thick) in enumerate((("accent", 0.040, 0.0125), ("trim", 0.043, 0.0065), ("accent", 0.040, 0.0120))):
        ring = KNOT + facing * (0.004 + step * 0.0135) + np.outer(np.cos(turn) * wide, side) + np.outer(np.sin(turn) * wide, other)
        form.merge(sweep(ring, thick, stuff, facing, 1.0, loop=True))
    form.merge(ball(0.034, "hair", KNOT + facing * 0.010, shade=0.8))
    return Piece(head.placed(form), "head", HEAD)


def hair_and_tie():
    return [crown(), tail(), tie()]


## Wide awake and ready to argue: straight lower lids, brows that dive toward the nose.
FACE = FaceLook(
    FacePaint(skin=SKIN, eyes=rgb("f0982c"), ink=rgb("2c1a20"), lips=rgb("a8513f"), blush=0.20, painted_lips=0.36),
    EyeShape(
        upper=((-18.6, -7.2), (-16.6, -0.8), (-11.6, 5.6), (-4.2, 9.8), (4.8, 11.0), (12.8, 9.6), (18.2, 6.0), (21.0, 2.4)),
        lower=((-18.6, -7.2), (-14.4, -10.4), (-7.6, -12.4), (0.8, -12.8), (8.8, -11.4), (15.4, -6.8), (21.0, 2.4)),
        iris=(11.9, 14.0), lashes=1.10, wing=1.20),
    BrowShape(line=((-17.0, 21.4), (-8.0, 25.6), (4.0, 30.2), (15.0, 32.0), (26.5, 28.4)), thick=(1.8, 3.6, 4.0, 2.7, 0.0)),
    MouthShape(wide=9.8, corners=0.8))
