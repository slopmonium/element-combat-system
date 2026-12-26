"""Verity's hair: a swept fringe, locks in gold rings, and a wound bun with a pin, a bow and ribbons."""
import numpy as np

from kit.body.skin import HEAD, hanging
from kit.parts import braids, cloth, hair, head, trinkets
from kit.shapes.form import Form, ball, curve, sweep, unit
from kit.shapes.piece import Piece

RIBBONS = cloth.ribbon_sheet()
KNOT = np.array((0.0, 0.196, 0.124))
## The way the bun looks, and what is beside and above it.
FACING = unit(np.array((0.0, 0.42, 0.91)))
ASIDE = unit(np.cross((0, 1, 0), FACING))
ABOVE = np.cross(FACING, ASIDE)
BUN = KNOT + FACING * 0.010
BOW = BUN - ABOVE * 0.066 + FACING * 0.010
## Level in front of the ears: where it reaches far down there, the hair folds over itself (`hair.folds`).
HAIRLINE = [(0, 0.178), (25, 0.176), (45, 0.162), (58, 0.142), (68, 0.128), (80, 0.119), (97, 0.112), (112, 0.092), (126, 0.060), (145, 0.036), (180, 0.026)]
## Degrees, height and distance from the head, from the root to the tip, then width and shade.
FRINGE = [
    ([(-22, 0.231, 0.004), (-34, 0.210, 0.020), (-48, 0.170, 0.022), (-55, 0.120, 0.012)], 0.0240, 0.96),
    ([(-20, 0.233, 0.008), (-16, 0.210, 0.028), (0, 0.170, 0.030), (18, 0.122, 0.018)], 0.0250, 1.03),
    ([(-20, 0.233, 0.007), (-2, 0.213, 0.029), (20, 0.170, 0.032), (38, 0.106, 0.019)], 0.0260, 0.96),
    ([(-18, 0.232, 0.006), (16, 0.215, 0.025), (42, 0.168, 0.030), (57, 0.086, 0.022)], 0.0260, 1.05),
    ([(-22, 0.234, 0.010), (-27, 0.210, 0.030), (-17, 0.170, 0.032), (-3, 0.132, 0.022)], 0.0170, 1.08),
]
## Any longer, they run into the shoulder plates when she raises her arms or dodges.
BESIDE_THE_FACE = [
    ([(58, 0.200, 0.006), (70, 0.140, 0.020), (71, 0.056, 0.018), (66, -0.012, 0.021), (62, -0.062, 0.014)], 0.0190, 1.00),
    ([(70, 0.190, 0.004), (81, 0.130, 0.015), (80, 0.060, 0.014), (74, 0.000, 0.012)], 0.0140, 0.92),
]
SQUARE = [(1, 0), (0, 1), (-1, 0), (0, -1)]
SIX = [(np.cos(turn), np.sin(turn)) for turn in np.linspace(0, 2 * np.pi, 7)[:-1]]


def pieces():
    form = hair.drawn_back(HAIRLINE, KNOT)
    form.merge(_fringe(), _locks_beside_the_face())
    dress = Form()
    dress.merge(_rings(), _pin(BUN + FACING * 0.020 + ABOVE * 0.008), _bow())
    return [
        Piece(head.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(head.unplaced(points))),
        Piece(head.placed(_bun()), "head", HEAD), Piece(head.placed(dress), "head", HEAD),
        Piece(head.placed(_ribbons()), "head", hanging(RIBBONS)),
    ]


def _fringe():
    """Swept from a parting on her left across the brow."""
    form = Form()
    for places, width, shade in FRINGE:
        form.merge(hair.lock(places, width, shade=shade, steps=12, full=0.62, sharp=0.60))
    return form


def _locks_beside_the_face():
    form = Form()
    for side in (-1, 1):
        for places, width, shade in BESIDE_THE_FACE:
            form.merge(hair.lock([(degrees * side, *rest) for degrees, *rest in places], width, shade=shade, steps=12, full=0.55, sharp=0.6))
    return form


def _rings():
    """Gold around the locks beside her face."""
    form = Form()
    for side in (-1, 1):
        at, below = hair.on_head(67.5 * side, 0.014, 0.020), hair.on_head(66 * side, -0.006, 0.0205)
        form.merge(_ring(at, below - at, 0.0165, 0.0095))
    return form


def _ring(at, along, radius, wide):
    along = unit(along)
    side = unit(np.cross(along, (0.02, 0.1, 1.0)))
    return sweep(_circle(at, side, np.cross(side, along), radius, 14), wide, "trim", lambda point: unit(point - at), 0.35, SQUARE, loop=True)


def _circle(at, across, up, radius, count):
    return [at + (across * np.cos(turn) + up * np.sin(turn)) * radius for turn in np.linspace(0, 2 * np.pi, count + 1)[:-1]]


def _bun(radius=0.049, high=0.046, count=7, turn=2.4):
    """Hair wound to the middle, held by a braid around it."""
    form = ball(1.0, "hair", BUN, (radius * 0.93, radius * 0.93, high * 0.86), 14, 8, 0.8)
    way = np.linspace(0, 1, 9)
    far, lift = radius * np.cos(way * np.pi / 2 * 0.96), high * np.sin(way * np.pi / 2)
    for number in range(count):
        angle = 2 * np.pi * number / count + way * turn
        path = BUN + ASIDE * (np.cos(angle) * far)[:, None] + ABOVE * (np.sin(angle) * far)[:, None] + FACING * lift[:, None]
        form.merge(hair.tuft(path, 0.017, lambda point: unit(point - BUN + 1e-6), steps=13, shade=(1.0, 0.92, 1.07)[number % 3], start=0.9, full=0.25, sharp=0.8))
    around = _circle(BUN + FACING * 0.002, ASIDE, ABOVE, 0.053, 12)
    return form.merge(braids.braid(around, lambda point: unit(FACING * 0.6 + unit(point - BUN)), 0.017, 16, loop=True, flat=0.8))


def _pin(at, lean=0.42, long=0.098, size=0.027):
    """Goes through the bun, with a glowing gem in a flat crown on its end that shows from behind."""
    way = unit(ASIDE + ABOVE * lean)
    across = unit(np.cross(way, FACING))
    start, end = at - way * long * 0.92, at + way * long
    gem = end + way * size * 0.40
    form = sweep([start, at, end], [0.0036, 0.0046, 0.0046], "trim", FACING, section=SIX)
    form.merge(ball(0.0085, "trim", start, columns=8, rows=6), ball(size * 0.44, "glow", gem, columns=10, rows=7))
    for angle, high in ((-1.15, 0.80), (-0.60, 0.95), (0.0, 1.25), (0.60, 0.95), (1.15, 0.80)):
        out = way * np.cos(angle) + across * np.sin(angle)
        foot = gem + out * size * 0.38
        form.merge(sweep([foot, foot + out * size * high * 0.35, foot + out * size * high], np.array([0.24, 0.26, 0.02]) * size, "trim", FACING, 0.6, SQUARE))
    return form.merge(_ring(end - way * size * 0.05, way, size * 0.24, size * 0.16))


def _bow():
    return trinkets.bow(BOW, (0, 0.05, 1), 0.058, 0.019).merge(ball(0.0095, "trim", BOW + (0, 0, 0.018), (1, 1, 0.6), 8, 5))


def _ribbons(wide=0.017):
    """Swing out and back, with a gold clasp near each end that hangs clear of the cape."""
    form = Form()
    for side, clasp in ((-1, -0.150), (1, -0.105)):
        path = [BOW + (0.004 * side, -0.004, 0.004), BOW + (0.022 * side, -0.036, 0.018), (0.046 * side, 0.040, 0.188), (0.047 * side, -0.035, 0.194), (0.036 * side, -0.090, 0.193), (0.047 * side, clasp - 0.030, 0.205)]
        form.merge(hair.ribbon(path, wide, "accent", (0.22 * side, 0, 1), 0.96, 16))
        line = curve(path, 80)
        at = line[np.argmin(abs(line[:, 1] - clasp))]
        form.merge(sweep([at + (share * wide * 1.12, 0, -0.22 * side * share * wide) for share in (-1, -0.5, 0.5, 1)], [0.0050, 0.0070, 0.0070, 0.0050], "trim", (0, 0, 1), 0.85, SQUARE))
    return form
