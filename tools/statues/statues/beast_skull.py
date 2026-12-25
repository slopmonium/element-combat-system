"""The skull of the beast. One walks in between its fangs, at 0, and out behind, toward -Z. The ground is at 0."""
import numpy as np

from statue_plan import Statue
from volumes import Ball, Beyond, Carved, Joined, Tube, Volume, both, curve

BONE, OLD = 0, 1
THICK = 0.62


class _Vault(Volume):
    """A tunnel along Z: rows of how far back, half-width, height, and how far its top is pinched."""

    def __init__(self, rows, tone=0, melt=0.4):
        self.rows = curve(np.array(rows, float), 60)
        self.tone, self.melt = tone, melt

    def box(self):
        return np.array([-self.rows[:, 1].max(), -self.rows[:, 2].max(), -self.rows[-1, 0]]), np.array([self.rows[:, 1].max(), self.rows[:, 2].max(), -self.rows[0, 0]])

    def distance(self, points):
        back = -points[:, 2]
        wide, high, pinched = (np.interp(back, self.rows[:, 0], self.rows[:, column]) for column in (1, 2, 3))
        x, y = points[:, 0], points[:, 1]
        wide = wide * (1 - pinched * np.clip(y / high, 0, 1) ** 2)
        near = np.sqrt((x / wide) ** 2 + (y / high) ** 2)
        steep = np.sqrt((x / wide ** 2) ** 2 + (y / high ** 2) ** 2)
        ends = np.maximum(self.rows[0, 0] - back, back - self.rows[-1, 0])
        return np.maximum(near * (near - 1) / np.maximum(steep, 1e-6), ends) * 0.8


def _case():
    rows = np.array([[-0.3, 2.75, 3.85, 0.05], [1.2, 2.95, 4.25, 0.12], [3.2, 3.15, 4.75, 0.22], [5.2, 3.9, 5.9, 0.25], [7.6, 5.0, 7.3, 0.18], [10.0, 4.8, 7.0, 0.10], [12.0, 3.9, 5.6, 0.05], [13.3, 3.3, 4.7, 0.0]])
    # Open in front and behind.
    inner = rows - [0, THICK, THICK, 0]
    inner[0, 0], inner[-1, 0] = -2.0, 15.0
    vault = Carved(_Vault(rows, BONE), _Vault(inner, melt=0.1))
    # Holes for eyes, nose, and behind the cheeks.
    eyes = both(Tube([(2.4, 4.15, -5.9), (6.4, 5.0, -6.7)], [0.75, 1.45], melt=0.35))
    eyes.melt = 0.35
    nose = both(Tube([(0.72, 3.4, 0.6), (0.62, 4.9, -0.9), (0.55, 5.9, -1.6)], [0.42, 0.50, 0.55], melt=0.25))
    nose.melt = 0.25
    temples = both(Ball((4.9, 3.9, -9.6), (1.7, 1.55, 1.25), melt=0.4))
    temples.melt = 0.4
    return Carved(vault, eyes, nose, temples)


def _ridges():
    crest = Tube([(0, 4.45, -1.6), (0, 5.7, -4.8), (0, 7.35, -8.0), (0, 7.45, -10.2), (0, 5.5, -13.6)], [0.22, 0.42, 0.60, 0.62, 0.30], BONE, 0.7, flat=1.3, up=(0, 1, 0))
    brows = both(Tube([(1.15, 5.75, -4.3), (2.7, 6.45, -5.3), (4.4, 6.05, -6.7), (5.15, 4.6, -7.9)], [0.28, 0.52, 0.56, 0.36], BONE, 0.2))
    brows.melt = 0.55
    cheeks = both(Tube([(3.05, 1.5, -3.0), (4.1, 2.35, -5.3), (5.15, 2.6, -7.6), (5.2, 2.2, -9.8), (4.6, 1.4, -11.4)], [0.35, 0.52, 0.46, 0.42, 0.45], BONE, 0.2))
    cheeks.melt = 0.5
    gums = both(Tube([(1.2, 3.45, -0.15), (2.25, 2.6, -0.3), (2.75, 1.2, -0.9), (3.0, 0.75, -3.2), (3.5, 0.6, -6.0)], [0.30, 0.42, 0.42, 0.40, 0.32], BONE, 0.2))
    gums.melt = 0.45
    back = both(Tube([(0, 4.95, -13.1), (2.1, 4.1, -13.1), (3.2, 2.1, -13.1), (3.35, -0.4, -13.0)], [0.42, 0.45, 0.48, 0.55], BONE, 0.2))
    back.melt = 0.4
    return [crest, brows, cheeks, gums, back]


def _teeth():
    fangs = both(Tube([(1.75, 3.35, -0.35), (2.02, 2.5, 0.25), (2.05, 1.6, 0.48), (1.78, 0.62, 0.22)], [0.50, 0.44, 0.32, 0.05], BONE, 0.1))
    fangs.melt = 0.16
    small = [both(Tube([(0.45 + 0.42 * n, 3.62 - 0.12 * n, 0.12), (0.46 + 0.43 * n, 3.0 - 0.10 * n, 0.28)], [0.20, 0.05], BONE, 0.1)) for n in range(2)]
    row = [both(Tube([(2.88 + 0.13 * n, 0.72, -1.7 - 0.95 * n), (2.92 + 0.13 * n, 0.15, -1.75 - 0.95 * n), (2.88 + 0.13 * n, -0.5, -1.9 - 0.95 * n)], [0.34, 0.27, 0.10], OLD, 0.1)) for n in range(5)]
    for tooth in small + row:
        tooth.melt = 0.12
    return [fangs, *small, *row]


def _jaw():
    """Half sunk into the ground."""
    jaw = both(Tube([(2.2, -0.35, 1.9), (3.35, -0.05, 0.6), (3.95, 0.05, -2.2), (4.5, 0.15, -5.4), (4.95, 0.75, -8.3), (5.0, 1.9, -9.3)], [0.36, 0.48, 0.52, 0.58, 0.55, 0.42], OLD, 0.2))
    jaw.melt = 0.12
    return jaw


STATUE = Statue(Carved(Joined(_case(), *_ridges(), *_teeth(), _jaw()), Beyond((0, -1.1, 0), (0, -1, 0), 0.02)), cell=0.13, triangles=11000, reach=0.7)
