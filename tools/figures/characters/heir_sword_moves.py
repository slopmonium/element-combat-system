"""How the eldest of the Heirs moves. It has never doubted whose crown it is: it stands upright with the greatsword on
its shoulder, as if there were nobody here worth lifting it for."""
from kit.moves.poses import Altered

GROUND = 0.01 ## how high the ball of a foot is that stands

READY = Altered({
    "hips": [(0, (0.01, 0.955, 0.03))], "pelvis": [(0, (0, -16, 0))], "chest": [(0, (3, -14, 0))], "head": [(0, (3, 0, -3))],
    "ball_l": [(0, (-0.15, GROUND, -0.20))], "sole_l": [(0, (0, 10, 0))], "ball_r": [(0, (0.20, GROUND, 0.10))], "sole_r": [(0, (0, -40, 0))],
    "hand": [(0, (0.300, 1.225, -0.270))], "aim": [(0, (0.38, 0.62, 0.68))], "flat": [(0, (0.92, -0.36, -0.10))], "elbow_r": [(0, (0.85, -0.50, 0.15))], "hold": [(0, 1)], "elbow_l": [(0, (-0.70, -0.70, 0.0))],
})

MOVES = {"ready": READY}
