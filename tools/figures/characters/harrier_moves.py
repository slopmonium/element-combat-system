"""How the Harrier moves. It never lands: it hangs in the air on slow, deep beats of its wings, and is gone when
it folds them. See kit/moves/prowling.py for what the parts mean. Its wings are its front legs there."""
from kit.moves.poses import Keyed
from kit.moves.prowling import both, carried

from characters.harrier import BODY


def _hanging(paw, lean, further=(0, 0, 0)):
    """Where a wing or a talon is that goes wherever the trunk does."""
    return carried(BODY, paw, (0, 0, 0), lean, further)[0]


REARED = (24, 0, 0)
READY = Keyed(60, loop=True, keys={
    "lean": [(0, REARED)], "head": [(0, (-24, 0, 0))],
    **both("hand", [(0, _hanging("hand_r", REARED, (-0.05, 0.17, -0.02)))]), **both("sole_hand", [(0, (24, 0, 24))]),
    **both("fingers", [(0, (0, 0, 8))]),
    **both("foot", [(0, _hanging("foot_r", REARED, (0, 0.02, -0.02)))]), **both("sole_foot", [(0, (-12, 0, 0))]), **both("toes", [(0, (0, 0, 0))]),
    "tail_root": [(0, (-14, 0, 0))], **both("vane", [(0, (0, -6, 0))]),
})

MOVES = {"ready": READY}
