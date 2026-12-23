"""Moves of Verity that are described here. All others are only in art/figures/verity.blend."""
from kit.moves.poses import Altered

## Both arms hang and swing from the shoulder against the legs. The sword trails behind, low and a
## little late, because it is heavy. The left foot is in front at 0, the right one at 16.
WALK = Altered({
    "hand": [(1, (0.34, 0.83, -0.05)), (9, (0.36, 0.79, 0.07)), (17, (0.37, 0.84, 0.18)), (25, (0.36, 0.79, 0.07))],
    "aim": [(4, (0.36, -0.42, 0.83)), (20, (0.28, -0.32, 0.90))],
    "elbow_r": [(0, (0.70, 0.0, 0.70))],
    "left": [(1, (-0.30, 0.89, 0.16)), (9, (-0.32, 0.81, 0.00)), (17, (-0.28, 0.90, -0.24)), (25, (-0.32, 0.81, 0.00))],
    "left_aim": [(4, (0.05, -0.45, -0.90)), (20, (0.15, 0.10, -1.00))],
    "elbow_l": [(0, (-0.45, 0.0, 0.90))],
})

## The same while running, wider and with the elbows bent. The sword is held further out, or its
## tip would touch the ground at every step.
RUN = Altered({
    "hand": [(1, (0.35, 0.87, -0.10)), (9, (0.40, 0.80, 0.10)), (17, (0.41, 0.90, 0.28)), (25, (0.40, 0.80, 0.10))],
    "aim": [(4, (0.45, -0.36, 0.82)), (20, (0.32, -0.20, 0.93))],
    "elbow_r": [(0, (0.75, 0.0, 0.65))],
    "left": [(1, (-0.31, 0.95, 0.18)), (9, (-0.33, 0.95, -0.06)), (17, (-0.24, 1.10, -0.40)), (25, (-0.33, 0.95, -0.06))],
    "left_aim": [(4, (0.05, -0.20, -1.00)), (20, (0.25, 0.70, -0.70))],
    "elbow_l": [(0, (-0.45, -0.1, 0.90))],
})

MOVES = {"walk": WALK, "run": RUN}
