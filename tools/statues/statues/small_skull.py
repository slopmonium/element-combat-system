"""The skull of something that ate grass, a metre long, looking along -Z. It lies on its jaw."""
from statue_plan import Statue
from volumes import Ball, Joined, Tube, both

BONE, OLD = 0, 1
_CASE = Joined(
    Ball((0, 0.27, 0.26), (0.185, 0.165, 0.21), BONE),
    Tube([(0, 0.27, 0.20), (0, 0.235, -0.12), (0, 0.155, -0.46)], [0.175, 0.125, 0.062], BONE, 0.08, flat=0.9, up=(0, 1, 0)),
    both(Ball((0.105, 0.135, 0.02), (0.045, 0.085, 0.24), BONE, 0.06)),
    both(Tube([(0.13, 0.31, -0.01), (0.175, 0.29, 0.10), (0.155, 0.22, 0.24)], [0.030, 0.034, 0.026], BONE, 0.04)),
    both(Tube([(0.09, 0.40, 0.28), (0.13, 0.52, 0.36), (0.12, 0.60, 0.47)], [0.034, 0.024, 0.010], OLD, 0.03)),
)
STATUE = Statue(_CASE, cell=0.022, triangles=260, reach=0.05)
