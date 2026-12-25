"""How the second of the Heirs moves. It never takes its eyes off anybody, its own kin least of all: side on, the spear
low in both hands with the point toward whoever is nearest."""
from kit.moves.poses import Altered

GROUND = 0.01 ## how high the ball of a foot is that stands

READY = Altered({
    "hips": [(0, (0.0, 0.930, 0.04))], "pelvis": [(0, (-3, -46, 0))], "chest": [(0, (-7, -48, 0))], "head": [(0, (-4, 4, 0))],
    "ball_l": [(0, (-0.10, GROUND, -0.30))], "sole_l": [(0, (0, 6, 0))], "ball_r": [(0, (0.19, GROUND, 0.26))], "sole_r": [(0, (0, -72, 0))],
    "hand": [(0, (0.285, 1.075, 0.150))], "aim": [(0, (-0.30, -0.10, -0.95))], "flat": [(0, (0.10, 0.99, -0.13))], "elbow_r": [(0, (0.60, -0.10, 0.80))],
    "left": [(0, (0.10, 1.010, -0.420))], "left_aim": [(0, (-0.30, -0.10, -0.95))], "left_flat": [(0, (0.95, 0.0, -0.30))], "elbow_l": [(0, (-0.70, -0.70, 0.0))], "left_curl": [(0, 1.0)], "hold": [(0, 0)],
})

MOVES = {"ready": READY}
