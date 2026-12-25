"""Two right hands that hold each other over a pass. X runs along the ridge. The one from -X is on the
+Z side, and the other is the same, turned around. Tone 1 is a sleeve, tone 2 its hem, tone 3 the
skin of the other hand."""
import numpy as np

from hands import hand
from statue_plan import Statue
from volumes import Band, Beyond, Carved, Joined, Tube, Turned

SKIN, SLEEVE, HEM, OTHER = 0, 1, 2, 3


def _arm():
    held = hand(
        wrist=(-2.5, 0.05, 0.52), wrist_wide=1.0,
        knuckles=[(0.95, 0.95, 0.66), (1.02, 0.40, 0.74), (0.90, -0.17, 0.70), (0.62, -0.68, 0.58)],
        fingers=[
            [(1.95, 0.12, 0.72), (2.52, -0.72, 0.42), (2.62, -1.12, -0.42), (2.45, -0.72, -1.12)],
            [(1.82, -0.50, 0.70), (2.02, -1.26, 0.28), (1.98, -1.42, -0.62), (1.82, -0.78, -1.28)],
            [(1.45, -0.98, 0.62), (1.42, -1.52, 0.05), (1.32, -1.38, -0.86), (1.20, -0.66, -1.32)],
            [(0.95, -1.28, 0.42), (0.82, -1.58, -0.15), (0.72, -1.36, -0.86), (0.64, -0.80, -1.20)],
        ],
        thumb=[(-1.55, 0.55, 0.52), (-0.75, 1.22, 0.62), (0.05, 1.52, 0.42), (0.85, 1.52, -0.12), (1.38, 1.22, -0.62)],
        back=(0, 0, 1), nails=[(0, -0.15, -1)] * 4, thumb_nail=(0.15, 0.95, -0.35))
    wrist = Tube([(-6.6, -0.6, 0.32), (-4.6, -0.22, 0.42), (-3.3, 0.0, 0.50), (-2.4, 0.05, 0.54)], [1.28, 1.16, 0.98, 1.0], SKIN, 0.5, flat=0.84, up=(0, 0, 1))
    bone = Tube([(-3.1, -0.55, 0.95), (-3.0, -0.60, 1.0)], [0.30, 0.30], SKIN, 0.35)
    return Joined(_sleeve(), Joined(wrist, held, bone), melt=0.05)


def _sleeve():
    way = [(-14.0, -4.4, -0.1), (-11.0, -2.5, 0.0), (-8.2, -1.25, 0.15), (-5.7, -0.55, 0.32)]
    cloth = Tube(way, [2.7, 2.35, 2.05, 2.2], SLEEVE, 0.1)
    # Folds run from the hem back up the arm, and hang on its lower side.
    folds = []
    for number, (turn, long, wide) in enumerate(((-100, 5.2, 0.42), (-60, 3.6, 0.34), (-140, 4.2, 0.36), (-20, 5.0, 0.30), (175, 3.2, 0.32), (30, 3.4, 0.28), (75, 4.8, 0.30), (120, 3.0, 0.28), (-80, 7.4, 0.30))):
        angle = np.radians(turn)
        line = []
        for share in (0.0, 0.35, 0.7, 1.0):
            x = -5.8 - long * share
            middle = np.array([np.interp(x, [p[0] for p in way], [p[axis] for p in way]) for axis in range(3)])
            wider = np.interp(x, [p[0] for p in way], [2.7, 2.35, 2.05, 2.2]) + 0.10 - 0.12 * share
            bend = angle + 0.5 * share * (-1) ** number
            line.append(middle + wider * np.array([0, np.sin(bend), np.cos(bend)]))
        folds.append(Tube(line, [wide * 1.25, wide * 1.2, wide * 0.9, 0.06], SLEEVE, 0.22))
    hem = Band((-5.78, -0.56, 0.32), (1, 0.18, 0.05), 0.34, 2.72, tone=HEM)
    opening = Tube([(-7.6, -1.05, 0.2), (-3.0, 0.1, 0.4)], [1.75, 2.5], SLEEVE, 0.12)
    ends = [Beyond((-5.42, 0, 0), (1, 0.12, 0))]
    return Carved(Joined(cloth, *folds, hem), *ends, opening)


_ONE = _arm()
STATUE = Statue(Joined(_ONE, Turned(_ONE, 0.04, swapped=(SKIN, OTHER))), cell=0.062, triangles=9000, reach=0.5)
