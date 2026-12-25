"""An eye like a dome, as high as a house. It looks toward -Z, and the ground is at 0. One can walk in through
the opening between its lids. The lid that shuts it is built in the game, by EyeLid."""
import numpy as np

from statue_plan import Statue
from volumes import Ball, Beyond, Carved, Joined, Tube, Volume, both

STONE, PALE, INSIDE = 0, 1, 2
MIDDLE = np.array([0, 1.2, 0])
OUTER, INNER = 8.6, 7.3
## The corners of the opening, and how high and low it goes between them, seen from in front.
CORNER, HIGH, LOW = (5.7, 2.0), 5.3, -0.45


def arc(end):
    """The circle that goes through both corners and through [end] between them: its middle's height, and radius."""
    rise = end - CORNER[1]
    radius = (CORNER[0] ** 2 + rise ** 2) / (2 * abs(rise))
    return end - np.sign(rise) * radius, radius


def edge(end, x):
    """How high one of the lids' edges is, this far to the side."""
    middle, radius = arc(end)
    return middle + np.sign(end - CORNER[1]) * np.sqrt(radius ** 2 - np.asarray(x, float) ** 2)


def on_dome(x, y, radius=OUTER):
    """The place on the dome that is there when one looks at it from in front."""
    x, y = np.asarray(x, float), np.asarray(y, float)
    return np.stack([x, y, -np.sqrt(np.maximum(radius ** 2 - x ** 2 - (y - MIDDLE[1]) ** 2, 0.01))], axis=-1)


class Opening(Volume):
    """What lies between the lids, all the way out."""

    def __init__(self, wider=0.0, melt=0.35):
        self.wider, self.melt = wider, melt

    def box(self):
        return np.array([-7.0, -1.6, -12.0]), np.array([7.0, 6.5, -2.0])

    def distance(self, points):
        around = [np.hypot(points[:, 0], points[:, 1] - middle) - radius for middle, radius in (arc(HIGH), arc(LOW))]
        return np.maximum(np.maximum(*around), points[:, 2] + 2.0) - self.wider


class _Shell(Volume):
    """Between two balls. Its inner side has a tone of its own."""

    def box(self):
        return MIDDLE - OUTER, MIDDLE + OUTER

    def distance(self, points):
        out = np.linalg.norm(points - MIDDLE, axis=1)
        return np.maximum(out - OUTER, INNER - out)

    def tones(self, points, distance):
        share = np.zeros((len(points), 4))
        within = np.clip((INNER + 0.45 - np.linalg.norm(points - MIDDLE, axis=1)) / 0.3, 0, 1)
        share[:, STONE], share[:, INSIDE] = 1 - within, within
        return share


def _rim(end, thick, over):
    x = np.linspace(-5.75, 5.75, 15)
    y = edge(end, np.clip(x, -5.69, 5.69)) + over
    return Tube(on_dome(x, y, OUTER + 0.05), thick * (0.55 + 0.45 * np.cos(x / 5.75 * np.pi / 2)), PALE, 0.3)


def _brow():
    x = np.linspace(-6.6, 6.6, 13)
    y = 7.35 - 0.055 * x ** 2 - 0.010 * np.abs(x) ** 3 * 0.5
    return Tube(on_dome(x, y, OUTER + 0.1), 0.30 + 0.52 * np.cos(x / 6.7 * np.pi / 2), STONE, 0.75)


def _crease():
    """The fold over the upper lid."""
    x = np.linspace(-5.6, 5.6, 13)
    return Tube(on_dome(x, edge(HIGH, x * 0.98) + 0.95 - 0.012 * x ** 2, OUTER + 0.12), 0.05 + 0.17 * np.cos(x / 5.7 * np.pi / 2), melt=0.22)


def _lashes():
    """They lie on the ground beside the way in."""
    result = []
    for x, long in ((3.15, 1.7), (4.15, 1.9), (5.0, 1.75), (5.75, 1.35)):
        root = on_dome(x, max(edge(LOW, min(x, 5.69)), -0.1) - 0.05, OUTER + 0.1)
        away = np.array([x * 0.16, 0, -1.0]) / np.hypot(x * 0.16, 1)
        lash = both(Tube([root, root + away * long * 0.5 + (0.1, -0.05, 0), root + away * long + (0.45, 0.38, 0)], [0.27, 0.20, 0.04], PALE, 0.1))
        lash.melt = 0.2
        result.append(lash)
    return result


def _corners():
    """Where the lids meet they run on for a little, as wrinkles."""
    lines = []
    for turn, long in ((0.38, 1.9), (0.02, 2.3), (-0.34, 1.7)):
        x = np.linspace(5.6, 5.6 + long, 5)
        line = both(Tube(on_dome(x, 2.0 + (x - 5.6) * turn, OUTER + 0.08), np.linspace(0.20, 0.03, 5), PALE, 0.1))
        line.melt = 0.2
        lines.append(line)
    return lines


def _body():
    foot = both(Ball((7.4, -0.5, 2.0), (2.0, 1.5, 4.2), STONE, 0.3))
    foot.melt = 1.0
    dome = Joined(_Shell(), foot, _brow(), _rim(HIGH, 0.44, 0.12), _rim(LOW, 0.34, -0.12), *_corners())
    hollow = Ball(MIDDLE, INNER, melt=0.05)
    return Joined(Carved(dome, _crease(), Opening(), hollow), *_lashes())


STATUE = Statue(Carved(_body(), Beyond((0, -1.2, 0), (0, -1, 0), 0.02)), cell=0.17, triangles=9000, reach=0.8)
