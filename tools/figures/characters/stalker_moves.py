"""How the Stalker moves. See kit/moves/prowling.py for what the parts mean."""
from kit.moves.poses import Keyed
from kit.moves.prowling import swaying

# Standing low in the middle of a step, with its head below its shoulder blades. Only the tail is restless.
ROUND = 240
READY = Keyed(ROUND, loop=True, keys={
    "body": swaying(ROUND, (0, -0.095, 0.02), (0, 0.007, 0), 3),
    "lean": [(0, (-4, 0, 0))],
    "chest": swaying(ROUND, (-3, 0, 0), (1.0, 1.0, 0), 3, 0.05),
    "hips": swaying(ROUND, (4, 0, 0), (0, 1.5, 1.2), 1, 0.05),
    "head": [(0, (6, 0, 0)), (60, (6, 6, 2)), (110, (5, 5, 2)), (140, (6, -7, -2)), (200, (5, -5, -2))],
    "jaw": swaying(ROUND, (6, 0, 0), (2.0, 0, 0), 3, 0.1),
    "hand_l": [(0, (-0.02, 0, -0.17))], "hand_r": [(0, (0.0, 0, 0.12))], "foot_l": [(0, (-0.02, 0, 0.12))], "foot_r": [(0, (0.02, 0, -0.15))],
    "tail_root": swaying(ROUND, (2, 0, 0), (0, 12, 0), 2, 0.0), "tail_middle": swaying(ROUND, (4, 0, 0), (0, 16, 0), 2, 0.12), "tail_tip": swaying(ROUND, (6, 0, 0), (0, 22, 0), 2, 0.26),
})

MOVES = {"ready": READY}
