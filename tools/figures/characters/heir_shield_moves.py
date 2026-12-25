"""How the youngest of the Heirs moves. It hides behind its shield and grieves, until somebody comes too near. The
shield is strapped to the forearm: see oma_moves.py."""
from kit.moves.poses import Altered

GROUND = 0.01 ## how high the ball of a foot is that stands

READY = Altered({
    "hips": [(0, (0.0, 0.815, 0.02))], "pelvis": [(0, (-4, -26, 0))], "chest": [(0, (-8, -30, 0))], "head": [(0, (-3, 2, 4))],
    "ball_l": [(0, (-0.17, GROUND, -0.24))], "sole_l": [(0, (0, 10, 0))], "ball_r": [(0, (0.21, GROUND, 0.16))], "sole_r": [(0, (0, -48, 0))],
    "hand": [(0, (0.410, 1.060, 0.020))], "aim": [(0, (-0.10, 0.52, -0.85))], "flat": [(0, (0.98, 0.10, -0.05))], "elbow_r": [(0, (0.75, -0.35, 0.60))], "hold": [(0, 0)],
    "left": [(0, (-0.120, 0.905, -0.430))], "left_aim": [(0, (0.0, 0.99, 0.08))], "left_flat": [(0, (-0.70, 0.0, 0.70))], "elbow_l": [(0, (-0.92, -0.36, 0.10))], "left_curl": [(0, 1.0)],
})

MOVES = {"ready": READY}
