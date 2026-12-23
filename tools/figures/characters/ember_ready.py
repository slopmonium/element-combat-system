"""How Ember stands: hammer on her shoulder, the free hand flat on her hip."""
from kit.moves.poses import Altered


def standing(hip=0.0):
    """[hip] is how much farther out the hand lies than on the first drafts, in metres."""
    return {"ready": Altered({
        "left": [(0, (-0.198 - hip, 0.992, -0.045))], "left_aim": [(0, (0.10, 0.80, -0.55))], "left_flat": [(0, (-0.38, 0.50, 0.78))],
        "elbow_l": [(0, (-1.0, 0.0, 0.45))], "left_curl": [(0, 0.05)]})}


MOVES = standing()
