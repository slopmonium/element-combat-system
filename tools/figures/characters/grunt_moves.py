"""How the Partisan moves, beyond what was carried over from the game. See kit/moves/poses.py."""
from kit.moves.poses import REST, Altered

## The club is larger than it was and went through the hood on its way back. Now it passes in front.
AS_IT_WAS = [(frame, REST) for frame in range(61)]
SLASH_RIGHT = Altered({
    "hand": [*AS_IT_WAS, (68, (-0.24, 0.98, -0.42)), (74, (0.06, 1.00, -0.50)), (80, (0.27, 1.10, -0.38)), (87, REST)],
    "aim": [*AS_IT_WAS, (68, (-0.80, -0.05, -0.60)), (74, (0.10, 0.00, -1.00)), (80, (0.50, 0.60, -0.62)), (87, REST)],
    "flat": [*AS_IT_WAS, (74, (0.00, 1.00, 0.00)), (87, REST)],
})

MOVES = {"slash_right": SLASH_RIGHT}
