"""How the Palimpsest stands, wrapped and torn loose. See kit/moves/prowling.py for what the parts mean. Lengths are
real ones: it stands a metre and a half tall."""
from kit.moves.poses import REST, Keyed
from kit.moves.prowling import both

## It cannot see, so it holds its head low and aside, and listens.
READY = Keyed(1, loop=True, keys={
    "body": [(0, (0, -0.05, 0.02))], "lean": [(0, (-1, 0, 0))], "chest": [(0, (-2, 0, 0))], "hips": [(0, (2, 0, 0))],
    "head": [(0, (2, 9, 5))], "jaw": [(0, REST)],
    "hand_l": [(0, (-0.03, 0, -0.13))], "hand_r": [(0, (0.03, 0, 0.08))], "foot_l": [(0, (-0.04, 0, 0.12))], "foot_r": [(0, (0.04, 0, -0.10))],
    **both("ear", [(0, (8, 0, 0))]), "tail_root": [(0, (0, 5, 0))], "tail_tip": [(0, (0, 8, 0))],
})

## About to leap, with its jaws wide open.
READY_BARE = Keyed(1, loop=True, keys={
    "body": [(0, (0, -0.13, 0.05))], "lean": [(0, (-5, 0, 0))], "chest": [(0, (-3, -3, 0))], "hips": [(0, (4, 3, 0))],
    "head": [(0, (4, -4, -3))], "jaw": [(0, (-30, 0, 0))],
    "hand_l": [(0, (-0.06, 0, 0.10))], "hand_r": [(0, (0.06, 0, -0.24))], "foot_l": [(0, (-0.05, 0, -0.12))], "foot_r": [(0, (0.05, 0, 0.14))],
    **both("ear", [(0, (24, 0, 0))]), "tail_root": [(0, (24, 8, 0))], "tail_tip": [(0, (16, 10, 0))],
})

MOVES = {"ready": READY, "ready_bare": READY_BARE}
