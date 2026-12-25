"""How the Partisan moves, beyond what was carried over from the game. See kit/moves/poses.py."""
from kit.moves.poses import REST, Altered, Keyed, by

## The club is larger than it was and went through the hood on its way back. Now it passes in front.
AS_IT_WAS = [(frame, REST) for frame in range(61)]
SLASH_RIGHT = Altered({
    "hand": [*AS_IT_WAS, (68, (-0.24, 0.98, -0.42)), (74, (0.06, 1.00, -0.50)), (80, (0.27, 1.10, -0.38)), (87, REST)],
    "aim": [*AS_IT_WAS, (68, (-0.80, -0.05, -0.60)), (74, (0.10, 0.00, -1.00)), (80, (0.50, 0.60, -0.62)), (87, REST)],
    "flat": [*AS_IT_WAS, (74, (0.00, 1.00, 0.00)), (87, REST)],
})

## The club hangs at their side.
AT_REST = {"hold": [(0, 0)], "hand": [(0, (0.36, 0.86, -0.02))], "aim": [(0, (0.12, -0.35, -0.93))], "elbow_r": [(0, (0.85, -0.10, 0.50))]}

## Holds a hand out to a fire, turns it over, and shifts their weight: 5 seconds.
WARM = Keyed(300, AT_REST | {
    "hips": [(0, by(0.015, -0.02, 0.02)), (150, by(-0.02, -0.025, 0.02)), (300, by(0.015, -0.02, 0.02))],
    "chest": [(0, (-9, 4, 1)), (150, (-11, 9, -1)), (300, (-9, 4, 1))],
    "head": [(0, (-12, 0, 0)), (90, (-14, 6, 0)), (140, (-4, -22, 0)), (190, (-4, -20, 0)), (240, (-13, 2, 0)), (300, (-12, 0, 0))],
    "left": [(0, (-0.17, 1.05, -0.53)), (75, (-0.14, 1.07, -0.55)), (150, (-0.18, 1.04, -0.51)), (230, (-0.15, 1.07, -0.54)), (300, (-0.17, 1.05, -0.53))],
    "left_aim": [(0, (0.10, 0.20, -0.97)), (300, (0.10, 0.20, -0.97))],
    "left_flat": [(0, (0.10, 0.95, 0.20)), (150, (0.90, 0.35, 0.15)), (300, (0.10, 0.95, 0.20))],
    "elbow_l": [(0, (-0.75, -0.55, 0.30))], "left_curl": [(0, 0.05), (150, 0.25), (300, 0.05)],
})

## Low behind something, an arm over the head: 1.2 seconds that follow each other.
DUCK = Keyed(72, AT_REST | {
    "hips": [(0, by(0, -0.40, 0.10)), (22, by(0.008, -0.415, 0.10)), (48, by(-0.006, -0.405, 0.10)), (72, by(0, -0.40, 0.10))],
    "chest": [(0, (-34, 10, 4)), (30, (-37, 8, 4)), (72, (-34, 10, 4))],
    "head": [(0, (-26, 0, 0)), (30, (-30, 3, 0)), (72, (-26, 0, 0))],
    "hand": [(0, (0.44, 0.40, 0.02))], "aim": [(0, (0.80, -0.06, 0.58))],
    "left": [(0, (-0.12, 1.20, -0.46)), (30, (-0.12, 1.17, -0.47)), (72, (-0.12, 1.20, -0.46))],
    "left_aim": [(0, (0.88, 0.35, -0.20))], "left_flat": [(0, (0.10, 0.60, -0.80))], "elbow_l": [(0, (-0.80, 0.10, -0.55))],
})

MOVES = {"slash_right": SLASH_RIGHT, "warm": WARM, "duck": DUCK}
