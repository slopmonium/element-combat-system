"""How the Oubliette stands, with its cage and without it. See kit/moves/poses.py."""
from kit.moves.poses import Altered, Keyed

GROUND = 0.03
DOWN = [(0, (0.0, -1.0, 0.0))]

## Heavy and upright: what is inside leans on the bars, and the fists hang from its wrists.
READY = Altered({
    "hips": [(0, (0.0, 0.775, 0.02))], "pelvis": [(0, (-3, -8, 0))], "chest": [(0, (-9, -10, 0))], "head": [(0, (-8, 0, 0))],
    "ball_l": [(0, (-0.215, GROUND, -0.17))], "sole_l": [(0, (0, 12, 0))], "ball_r": [(0, (0.225, GROUND, 0.07))], "sole_r": [(0, (0, -24, 0))],
    "hold": [(0, 0)], "curl": [(0, 1.0)], "left_curl": [(0, 1.0)],
    "hand": [(0, (0.500, 0.800, -0.110))], "aim": DOWN, "flat": [(0, (0.0, 0.0, -1.0))], "elbow_r": [(0, (0.95, 0.10, 0.30))],
    "left": [(0, (-0.490, 0.810, -0.260))], "left_aim": DOWN, "left_flat": [(0, (0.0, 0.0, -1.0))], "elbow_l": [(0, (-0.95, 0.10, 0.30))],
})

## What comes out: bent double, its long arms ahead of it.
READY_BARE = Keyed(1, loop=True, keys={
    "hips": [(0, (0.0, 0.700, 0.10))], "pelvis": [(0, (-22, -14, 0))], "chest": [(0, (-46, -20, 0))], "head": [(0, (-8, 4, 0))],
    "ball_l": [(0, (-0.200, GROUND, -0.24))], "sole_l": [(0, (0, 10, 0))], "ball_r": [(0, (0.215, GROUND, 0.22))], "sole_r": [(0, (-14, -26, 0))],
    "hold": [(0, 0)], "curl": [(0, 0.2)], "left_curl": [(0, 0.2)],
    "hand": [(0, (0.400, 0.620, -0.440))], "aim": [(0, (-0.2, 0.3, -0.95))], "flat": [(0, (0.0, 0.95, 0.30))], "elbow_r": [(0, (0.85, 0.20, 0.45))],
    "left": [(0, (-0.360, 0.560, -0.620))], "left_aim": [(0, (0.2, 0.3, -0.95))], "left_flat": [(0, (0.0, 0.95, 0.30))], "elbow_l": [(0, (-0.85, 0.20, 0.45))],
})

MOVES = {"ready": READY, "ready_bare": READY_BARE}
