"""How the Doorward stands, behind its door and without it. The door is strapped to the forearm: see oma_moves.py."""
from kit.moves.poses import Altered, Keyed

GROUND = 0.03

## All of it is behind the door, and the key stands beside it like the halberd of a guard.
READY = Altered({
    "hips": [(0, (0.0, 0.985, 0.03))], "pelvis": [(0, (-4, -22, 0))], "chest": [(0, (-8, -24, 0))], "head": [(0, (-2, 0, 0))],
    "ball_l": [(0, (-0.17, GROUND, -0.20))], "sole_l": [(0, (0, 10, 0))], "ball_r": [(0, (0.20, GROUND, 0.17))], "sole_r": [(0, (0, -46, 0))],
    "hold": [(0, 0)], "hand": [(0, (0.440, 1.060, -0.040))], "aim": [(0, (0.10, 0.98, -0.16))], "flat": [(0, (0.0, 0.16, 0.98))], "elbow_r": [(0, (0.80, -0.30, 0.55))],
    "left": [(0, (0.045, 1.070, -0.440))], "left_aim": [(0, (0.0, 1.0, 0.03))], "left_flat": [(0, (-0.70, 0.0, 0.70))], "elbow_l": [(0, (-0.90, -0.10, -0.42))], "left_curl": [(0, 1.0)],
})

## About to run: far ahead of its feet, the key trailing behind.
READY_BARE = Keyed(1, loop=True, keys={
    "hips": [(0, (0.0, 0.840, 0.10))], "pelvis": [(0, (-26, -10, 0))], "chest": [(0, (-48, -18, 0))], "head": [(0, (-10, 4, 0))],
    "ball_l": [(0, (-0.13, GROUND, -0.30))], "sole_l": [(0, (0, 6, 0))], "ball_r": [(0, (0.14, GROUND, 0.46))], "sole_r": [(0, (-34, -10, 0))],
    "hold": [(0, 0)], "hand": [(0, (0.490, 0.930, 0.090))], "aim": [(0, (0.30, 0.10, 0.95))], "flat": [(0, (0.95, 0.0, -0.30))], "elbow_r": [(0, (0.55, 0.40, 0.75))],
    "left": [(0, (-0.300, 0.880, -0.500))], "left_aim": [(0, (0.3, 0.6, -0.70))], "elbow_l": [(0, (-0.85, 0.05, 0.50))], "left_curl": [(0, 0.8)],
})

MOVES = {"ready": READY, "ready_bare": READY_BARE}
