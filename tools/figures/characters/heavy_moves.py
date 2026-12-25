"""What the Colossus does beyond the moves that were carried over from the game. See kit/moves/poses.py."""
from kit.moves.poses import Keyed, by

## On one knee almost, leaning on the maul: 1.2 seconds that follow each other.
DUCK = Keyed(72, {
    "hips": [(0, by(0, -0.36, 0.10)), (30, by(0.008, -0.372, 0.10)), (72, by(0, -0.36, 0.10))],
    "chest": [(0, (-30, 6, 0)), (30, (-33, 5, 0)), (72, (-30, 6, 0))],
    "head": [(0, (-20, 0, 0)), (30, (-24, 2, 0)), (72, (-20, 0, 0))],
    "hold": [(0, 0)], "hand": [(0, (0.50, 0.62, -0.10))], "aim": [(0, (0.86, 0.06, 0.50))], "elbow_r": [(0, (0.85, -0.05, 0.50))],
    "left": [(0, (-0.05, 1.24, -0.44)), (30, (-0.05, 1.21, -0.45)), (72, (-0.05, 1.24, -0.44))],
    "left_aim": [(0, (0.88, 0.30, -0.25))], "left_flat": [(0, (0.10, 0.60, -0.80))], "elbow_l": [(0, (-0.80, 0.10, -0.55))],
})

MOVES = {"duck": DUCK}
