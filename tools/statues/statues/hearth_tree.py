"""A tree so old that its roots have become a hall. One goes in from +Z, where the ground is at 0. Tone 1
is the wood inside, tone 2 bare old wood on the backs of the roots."""
import numpy as np

from statue_plan import Statue
from volumes import Ball, Beyond, Carved, Joined, Loft, Tube

BARK, INSIDE, OLD = 0, 1, 2
## Degrees from the way in, to the right: where one can go through, how wide and how high.
DOORS = [(0, 1.75, 4.0), (112, 1.25, 3.0), (-104, 1.35, 3.2), (176, 1.15, 2.7)]
## Degrees of the roots, how far out they reach, how thick they are, and how high up they begin.
ROOTS = [(27, 15.0, 1.15, 10.5), (-29, 16.5, 1.2, 11.5), (62, 12.5, 0.9, 8.5), (-66, 13.5, 1.0, 9.0), (86, 16.0, 1.1, 12.0), (139, 15.5, 1.1, 11.0), (-82, 11.5, 0.75, 8.0), (-133, 16.0, 1.15, 12.0), (156, 12.0, 0.8, 8.5), (-159, 13.0, 0.9, 9.0)]
## How wide the tree is at each height.
FLARE = np.array([(-1.5, 8.0), (0.0, 7.7), (2.0, 7.3), (4.5, 6.6), (7.0, 5.4), (9.5, 4.3), (13.0, 3.5), (18.0, 3.0), (24.0, 2.7), (27.5, 2.3)])
## Where the boughs end: degrees, how far out, how high, how thick they begin.
BOUGHS = [(15, 11.5, 31.5, 1.25), (78, 13.0, 29.0, 1.35), (140, 11.0, 32.5, 1.2), (-160, 12.5, 29.5, 1.3), (-98, 11.0, 33.0, 1.15), (-42, 13.0, 30.0, 1.3), (45, 5.0, 36.5, 1.0), (-130, 5.0, 37.0, 1.0)]


def _way(degrees):
    return np.array([np.sin(np.radians(degrees)), 0, np.cos(np.radians(degrees))])


def _wide(height):
    return np.interp(height, FLARE[:, 0], FLARE[:, 1])


def _root(number, degrees, reach, thick, top):
    """Down the outside of the hall, and out over the ground until it dives in."""
    turn = (-1) ** number * 7
    line, widths = [], []
    for share, bend in ((1.0, -1.6), (0.72, -0.9), (0.45, 0.0), (0.2, 0.5)):
        height = top * share
        line.append(_way(degrees + turn * bend) * (_wide(height) - 0.15 + 0.35 * (1 - share)) + [0, height, 0])
        widths.append(thick * (1.12 - 0.42 * share))
    for share, bend, height in ((0.35, 0.9, 0.75), (0.68, 0.1, 0.25), (1.0, -1.2, -0.9)):
        line.append(_way(degrees + turn * bend) * (8.0 + (reach - 8.0) * share) + [0, height * thick, 0])
        widths.append(thick * (1.0 - 0.62 * share))
    return Tube(line, widths, BARK, melt=0.75, flat=0.92, up=_way(degrees))


def _twigs():
    """Smaller roots that cross the large ones, so that the wall looks woven."""
    result = []
    for number in range(13):
        start = -170 + number * 27.5
        lean = 26 * (-1) ** number
        line = [_way(start + lean * share) * (_wide(height) + 0.10) + [0, height, 0] for share, height in ((0, 10.5), (0.35, 7.6), (0.75, 4.6), (1.0, 1.8))]
        line.append(_way(start + lean * 1.1) * 9.0 + [0, -0.6, 0])
        result.append(Tube(line, [0.18, 0.34, 0.42, 0.46, 0.34], BARK, melt=0.35))
    return result


def _bough(degrees, out, high, thick):
    side = _way(degrees + 90)
    foot = _way(degrees)
    line = [[0, 17.0, 0], foot * 1.6 + [0, 22.5, 0], foot * out * 0.45 + side * 0.9 + [0, 22.5 + (high - 22.5) * 0.55, 0], foot * out * 0.78 - side * 0.6 + [0, high - 1.6, 0], foot * out + [0, high, 0]]
    return Tube(line, [thick * 1.1, thick * 1.15, thick * 0.85, thick * 0.55, 0.16], BARK, melt=0.9)


def _fork(degrees, out, high, turn):
    foot, tip = _way(degrees) * out * 0.5 + [0, 22.5 + (high - 22.5) * 0.58, 0], _way(degrees + turn) * out * 0.95 + [0, high + 1.5, 0]
    return Tube([foot, (foot + tip) / 2 + [0, 0.8, 0], tip], [0.6, 0.38, 0.12], BARK, melt=0.5)


def _doorway(degrees, wide, high):
    ahead = _way(degrees)
    return Tube([ahead * 3.0 + [0, high - wide, 0], ahead * 10.5 + [0, high - wide * 0.8, 0]], [wide, wide * 1.25], melt=0.45), Tube([ahead * 3.0 + [0, 0.2, 0], ahead * 10.5 + [0, 0.2, 0]], [wide * 1.05, wide * 1.3], melt=0.3)


def _hall():
    """A vault: round below, and pointed where the roots meet."""
    return Loft([(-3.0, 6.1, 6.1), (0.0, 6.1, 6.1), (2.5, 5.9, 5.9), (4.5, 5.0, 5.0), (6.3, 3.4, 3.4), (7.6, 1.5, 1.5), (8.1, 0.5, 0.5)], INSIDE, melt=0.35, folds=(11, 0.035, 0.0, 8.0))


def _ribs():
    """Roots that stand out of the walls inside, and meet above the fire."""
    result = []
    for degrees, *_ in ROOTS:
        line = [_way(degrees) * 6.15 + [0, -0.6, 0], _way(degrees + 3) * 5.95 + [0, 2.5, 0], _way(degrees - 3) * 5.0 + [0, 4.7, 0], _way(degrees + 5) * 3.2 + [0, 6.6, 0], _way(degrees) * 0.9 + [0, 8.0, 0]]
        result.append(Tube(line, [0.50, 0.40, 0.34, 0.32, 0.30], INSIDE, melt=0.4))
    return result


def _knots():
    return [Ball(_way(degrees) * (_wide(high) + 0.12) + [0, high, 0], (size, size * 1.15, size), OLD, melt=0.5) for degrees, high, size in ((8, 9.6, 0.75), (-150, 14.0, 0.7), (100, 16.5, 0.6), (-60, 19.0, 0.55))]


def _tree():
    trunk = Loft([(high, wide, wide) for high, wide in FLARE], BARK, melt=0.6, folds=(9, 0.05, 26.0, 28.0))
    outside = Joined(trunk, *[_root(number, *root) for number, root in enumerate(ROOTS)], *_twigs(), *[_bough(*bough) for bough in BOUGHS], *[_fork(degrees, out, high, turn) for (degrees, out, high, _), turn in zip(BOUGHS[:6], (30, -32, 28, 34, -30, -28))], *_knots())
    ways = [part for door in DOORS for part in _doorway(*door)]
    hollow = Carved(outside, _hall(), *ways)
    return Carved(Joined(hollow, *_ribs()), Beyond((0, -1.2, 0), (0, -1, 0), 0.05))


STATUE = Statue(_tree(), cell=0.21, triangles=13800, reach=1.3)
