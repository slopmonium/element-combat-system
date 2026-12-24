"""How the Rabble moves. See kit/moves/poses.py."""
from kit.moves.poses import Altered

## Crouched on bowed legs with the jug behind the shoulder, ready to throw it and run.
READY = Altered({
    "hips": [(0, (0.0, 0.325, 0.05))], "pelvis": [(0, (-20, -12, 0))], "chest": [(0, (-34, -14, 0))], "head": [(0, (6, 0, -7))],
    "ball_l": [(0, (-0.155, 0.01, -0.10))], "sole_l": [(0, (0, 24, 0))], "ball_r": [(0, (0.165, 0.01, 0.06))], "sole_r": [(0, (-6, -42, 0))],
    "hand": [(0, (0.330, 0.560, 0.020))], "aim": [(0, (0.30, 0.94, -0.10))], "flat": [(0, (1.0, -0.30, 0.0))], "elbow_r": [(0, (0.80, -0.50, 0.30))],
    "left": [(0, (-0.270, 0.330, -0.290))], "left_aim": [(0, (0.20, 0.30, -0.90))], "left_flat": [(0, (0.80, -0.50, 0.0))], "elbow_l": [(0, (-0.90, -0.20, 0.30))], "left_curl": [(0, 0.5)],
})

MOVES = {"ready": READY}
