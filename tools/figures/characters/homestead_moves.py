"""How the Homestead moves. See kit/moves/prowling.py for what the parts mean. Lengths are real ones."""
from kit.moves.poses import Keyed
from kit.moves.prowling import swaying

# It stands, breathes so slowly that one could miss it, and the lantern swings after it.
ROUND = 300
READY = Keyed(ROUND, loop=True, keys={
    "body": swaying(ROUND, (0, -0.03, 0), (0.012, 0.014, 0), 2),
    "head": [(0, (0, 0, 0)), (70, (2, 9, 2)), (130, (0, 7, 2)), (200, (3, -10, -2)), (260, (1, -6, -1))],
    "jaw": swaying(ROUND, (-2, 0, 0), (2, 0, 0), 2, 0.1),
    "lamp": swaying(ROUND, (0, 0, 0), (5, 0, 4), 3, 0.1),
    "tail_root": swaying(ROUND, (0, 0, 0), (0, 8, 0), 2, 0.1),
    "hand_l": [(0, (0, 0, -0.10))], "hand_r": [(0, (0, 0, 0.08))], "foot_l": [(0, (0, 0, 0.08))], "foot_r": [(0, (0, 0, -0.10))],
})

MOVES = {"ready": READY}
