"""The king without his head, his right arm and one shin, as he sat: upright, looking along -Z, the edge of
his seat at 0. His left is at -X. Tone 1 is his robe, tone 2 gold."""
import numpy as np

from hands import hand
from statue_plan import Statue
from volumes import Ball, Band, Broken, Joined, Loft, Moved, Slab, Tube, both

STONE, ROBE, GOLD = 0, 1, 2


def _trunk():
    body = Loft([[-1.6, 3.3, 2.3], [0.0, 4.2, 2.9], [3.0, 3.75, 2.45], [6.0, 4.35, 2.70], [9.0, 5.1, 2.85], [11.0, 5.0, 2.55], [12.4, 3.6, 2.05], [13.4, 1.9, 1.6]], ROBE, edge=0.6)
    neck = Broken(Tube([(0, 11.5, 0.1), (0, 13.4, 0.05), (0, 15.6, 0.0)], [2.2, 1.68, 1.62], STONE, 0.4), (0, 14.7, 0), (0.12, 1, 0.1), 0.4, 7)
    shoulders = both(Ball((4.75, 10.9, 0.1), (2.0, 1.95, 2.05), ROBE), 0.1)
    shoulders.melt = 1.1
    chest = both(Ball((1.9, 9.3, -1.55), (2.1, 1.7, 1.25), ROBE), 0.4)
    chest.melt = 0.9
    # Folds that fall from the shoulders and are gathered by the belt, and spread again below it.
    folds = []
    for side in (-1, 1):
        for number, top in enumerate((1.6, 2.6, 3.6, 4.4)):
            waist = 0.45 + number * 0.92
            folds.append(Tube([(side * top, 11.2 - number * 0.25, -2.15 + 0.16 * number ** 2), (side * (top + 0.15), 8.6, -2.78 + 0.20 * number ** 2), (side * (waist + 0.55), 5.6, -2.72 + 0.16 * number ** 2), (side * waist, 3.2, -2.50 + 0.17 * number ** 2)], [0.12, 0.34, 0.30, 0.16], ROBE, 0.30))
            folds.append(Tube([(side * waist, 2.5, -2.55 + 0.16 * number ** 2), (side * (waist + 0.2), 0.9, -2.95 + 0.17 * number ** 2), (side * (waist + 0.35), -0.8, -2.65 + 0.17 * number ** 2)], [0.16, 0.32, 0.30], ROBE, 0.30))
    belt = Loft([[2.25, 4.08, 2.76], [2.8, 4.02, 2.72], [3.35, 4.06, 2.74]], GOLD, 0.05, edge=0.16)
    # A broad collar lies over the shoulders.
    collar = Joined(
        Loft([[9.9, 5.15, 3.36, 0.05], [10.6, 5.5, 3.26, 0.05], [11.7, 5.3, 2.95, 0.05], [12.7, 3.6, 2.42, 0.05], [13.4, 2.1, 1.95, 0.05]], STONE, edge=0.14),
        Loft([[9.66, 5.22, 3.48, 0.05], [9.95, 5.32, 3.50, 0.05], [10.22, 5.44, 3.44, 0.05]], GOLD, 0.05, edge=0.10), melt=0.06)
    return Joined(body, neck, shoulders, chest, *folds, belt, collar)


def _lap():
    """Thighs, and the robe stretched from knee to knee."""
    thighs = both(Tube([(2.0, 0.2, 0.4), (2.2, -0.35, -4.0), (2.4, -0.9, -7.4), (2.4, -1.7, -8.35)], [2.0, 1.98, 1.85, 1.62], ROBE, 0.3))
    thighs.melt = 0.7
    cloth = Slab((0, -1.05, -4.9), (2.3, 0.75, 3.9), 0.5, ROBE, 0.9)
    folds = []
    for number in range(5):
        far = -2.6 - 1.35 * number
        folds.append(Tube([(-2.0, 1.28 - 0.18 * number, far), (-0.9, 0.05 - 0.16 * number, far - 0.5), (0.2, -0.25 - 0.16 * number, far - 0.62), (1.1, 0.12 - 0.16 * number, far - 0.38), (2.1, 1.25 - 0.18 * number, far + 0.15)], [0.10, 0.30, 0.34, 0.30, 0.10], ROBE, 0.35))
    hanging = Slab((0, -3.2, -8.35), (2.3, 2.2, 0.55), 0.4, ROBE, 0.6)
    drops = [Tube([(x, -1.1, -8.85), (x * 1.05 + 0.1, -3.2, -9.0), (x * 1.1, -5.3, -8.9)], [0.12, 0.30, 0.36], ROBE, 0.28) for x in (-1.6, -0.75, 0.1, 0.95, 1.75)]
    hem = Slab((0, -5.35, -8.45), (2.5, 0.30, 0.82), 0.15, GOLD, 0.06)
    return Joined(thighs, cloth, *folds, hanging, *drops, hem, melt=0.8)


def shin(side=0.0, tone=ROBE):
    """From the knee down, with the toes ahead."""
    leg = Tube([(side, 0.1, 0.0), (side, -2.4, 0.42), (side, -5.6, 0.25), (side, -7.9, 0.1)], [1.66, 1.58, 1.28, 1.36], tone, 0.4)
    folds = [Tube([(side + 1.5 * np.sin(a), -0.6, 0.2 - 1.45 * np.cos(a)), (side + 1.50 * np.sin(a + 0.15), -3.8, 0.35 - 1.42 * np.cos(a + 0.15)), (side + 1.40 * np.sin(a), -7.7, 0.1 - 1.38 * np.cos(a))], [0.10, 0.26, 0.32], tone, 0.26) for a in np.radians((-140, -85, -35, 20, 65, 115))]
    hem = Band((side, -7.95, 0.1), (0, 1, 0), 0.24, 1.70, up=(0, 0, 1), tone=GOLD)
    ankle = Tube([(side, -7.6, 0.15), (side, -8.9, 0.2)], [0.95, 0.92], STONE, 0.1)
    shoe = Joined(Ball((side, -9.05, 0.25), (0.98, 0.72, 1.15), STONE), Tube([(side, -9.0, -0.1), (side, -9.12, -1.5), (side, -9.2, -2.75), (side, -9.0, -3.35)], [0.92, 0.90, 0.66, 0.34], STONE, 0.4, flat=0.72))
    sole = Slab((side, -9.72, -1.2), (0.92, 0.16, 2.05), 0.12, ROBE, 0.06)
    shoe.melt = 0.35
    return Joined(leg, *folds, hem, ankle, shoe, sole)



def _left_arm():
    upper = Tube([(-4.9, 10.6, 0.1), (-6.0, 7.8, 0.1), (-6.6, 4.7, -0.2)], [1.75, 1.72, 1.55], ROBE, 0.8)
    lower = Tube([(-6.6, 4.8, 0.0), (-6.55, 4.35, -2.4), (-6.45, 4.0, -4.7)], [1.52, 1.42, 1.50], ROBE, 0.6)
    # The sleeve hangs below the forearm.
    hangs = Tube([(-6.6, 3.9, -0.4), (-6.55, 2.75, -2.6), (-6.45, 1.75, -4.55)], [1.0, 1.10, 0.62], ROBE, 1.0)
    folds = [Tube([(-6.6 + 1.42 * s, 5.0 - 0.3 * n, -0.2), (-6.55 + 1.50 * s, 3.6 - 0.45 * n, -2.2), (-6.45 + 1.15 * s, 2.7 - 0.55 * n, -4.55)], [0.12, 0.30, 0.26], ROBE, 0.28) for s in (-1, 1) for n in (0, 1)]
    hem = Band((-6.45, 3.15, -5.05), (0, 0.12, 1), 0.22, 1.68, 2.25, tone=GOLD)
    held = hand(
        wrist=(-6.42, 3.95, -5.7), wrist_wide=0.85,
        knuckles=[(-5.68, 4.18, -7.75), (-6.13, 4.28, -7.98), (-6.60, 4.25, -7.93), (-7.05, 4.10, -7.68)],
        fingers=[
            [(-5.60, 4.02, -8.75), (-5.60, 3.10, -9.02), (-5.66, 2.38, -8.48)],
            [(-6.10, 4.08, -9.05), (-6.10, 3.05, -9.32), (-6.13, 2.28, -8.70)],
            [(-6.62, 4.05, -8.98), (-6.62, 3.02, -9.22), (-6.62, 2.28, -8.62)],
            [(-7.12, 3.92, -8.55), (-7.13, 3.05, -8.76), (-7.10, 2.42, -8.28)],
        ],
        thumb=[(-5.75, 3.85, -6.15), (-5.15, 3.55, -6.85), (-4.95, 3.00, -7.55), (-5.10, 2.55, -8.05)],
        back=(0, 1, 0.1), nails=[(0, 0.1, -1)] * 4, thumb_nail=(1, 0.2, -0.2), size=0.80)
    wrist = Tube([(-6.45, 3.95, -4.2), (-6.42, 3.95, -5.8)], [0.98, 0.86], STONE, 0.4)
    return Joined(upper, lower, hangs, *folds, hem, Joined(held, wrist), melt=0.7)


def _right_shoulder():
    return Broken(Tube([(4.9, 10.8, 0.1), (6.6, 11.6, 0.15), (8.5, 11.95, 0.45), (10.4, 12.2, 0.6)], [1.8, 1.72, 1.58, 1.5], ROBE, 0.9), (9.6, 12.2, 0.5), (1, 0.12, 0), 0.4, 3)


def _knees():
    left = Moved(shin(), (-2.4, -1.75, -8.0), 0.6)
    right = Broken(Tube([(2.4, -1.5, -8.0), (2.4, -4.2, -7.8), (2.4, -6.0, -7.8)], [1.66, 1.52, 1.45], ROBE, 0.6), (2.4, -4.6, -7.8), (0.1, -1, 0.1), 0.45, 5)
    return left, right


STATUE = Statue(Joined(_trunk(), _lap(), *_knees(), _left_arm(), _right_shoulder()), cell=0.15, triangles=13000, reach=0.8)
