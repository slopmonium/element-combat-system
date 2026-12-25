"""The other half of his right arm, as it lies on the ground: palm down, from the break at 0 along +Z."""
from hands import hand
from statue_plan import Statue
from volumes import Band, Broken, Joined, Tube
import numpy as np

STONE, ROBE, GOLD = 0, 1, 2


def _arm():
    sleeve = Tube([(0, 0.55, -1.0), (0.1, 0.45, 3.0), (0, 0.25, 6.2), (-0.1, 0.0, 8.1)], [1.52, 1.50, 1.36, 1.52], ROBE, 0.2, flat=0.88)
    folds = [Tube([(1.32 * np.sin(a), 0.5 + 1.18 * np.cos(a), 1.2 + n * 0.5), (1.36 * np.sin(a + 0.3), 0.35 + 1.16 * np.cos(a + 0.3), 4.8), (1.36 * np.sin(a), 0.05 + 1.22 * np.cos(a), 8.0)], [0.08, 0.22, 0.26], ROBE, 0.28) for n, a in enumerate(np.radians((-100, -62, -28, 30, 64, 100)))]
    hem = Band((-0.1, 0.0, 9.05), (0, 0, 1), 0.24, 1.72, 1.52, tone=GOLD)
    wrist = Tube([(-0.1, 0.1, 7.6), (-0.1, 0.05, 9.0), (-0.1, 0.08, 9.8)], [1.05, 0.95, 0.90], STONE, 0.1, flat=0.8)
    held = hand(
        wrist=(-0.1, 0.12, 9.7), wrist_wide=0.88,
        knuckles=[(0.80, 0.28, 11.55), (0.27, 0.36, 11.85), (-0.28, 0.34, 11.78), (-0.80, 0.24, 11.45)],
        fingers=[
            [(1.00, 0.40, 12.5), (1.10, 0.18, 13.3), (1.12, -0.10, 13.8)],
            [(0.32, 0.46, 12.95), (0.36, 0.20, 13.8), (0.38, -0.10, 14.4)],
            [(-0.42, 0.44, 12.85), (-0.50, 0.18, 13.7), (-0.54, -0.10, 14.25)],
            [(-1.08, 0.32, 12.3), (-1.24, 0.12, 13.0), (-1.32, -0.12, 13.45)],
        ],
        thumb=[(0.65, 0.05, 10.0), (1.40, 0.02, 10.75), (1.88, 0.02, 11.5), (2.05, -0.08, 12.2)],
        back=(0, 1, 0), nails=[(0, 1, 0.2)] * 4, thumb_nail=(0.3, 1, 0), size=0.80)
    return Joined(sleeve, *folds, hem, Joined(wrist, held), melt=0.05)


STATUE = Statue(Broken(_arm(), (0, 0.5, 0), (0.1, 0.1, -1), 0.45, 9), cell=0.085, triangles=5000, reach=0.45)
