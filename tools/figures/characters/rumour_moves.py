"""How the Rumour moves. It never touches the ground: its hips hang almost four tenths of a metre higher than those of
somebody who stands. One finger is on its lips, and the other hand invites one to come closer."""
import numpy as np

from kit.moves.loops import breathing
from kit.moves.poses import Altered


def pointed(side, at, points, back):
    """A hand: its place, where the fingers point and where its back looks."""
    points, back = (np.array(way, float) / np.linalg.norm(way) for way in (points, back))
    place, prefix = ("hand", "") if side > 0 else ("left", "left_")
    return {place: [(0, at)], f"{prefix}aim": [(0, tuple(side * np.cross(-points, back)))], f"{prefix}flat": [(0, tuple(-points))]}


READY = Altered({
    "hips": [(0, (0.02, 1.300, 0.03))], "pelvis": [(0, (6, -14, 4))], "chest": [(0, (-14, -10, -5))], "head": [(0, (4, 14, 9))], "hold": [(0, 0)],
    "ball_l": [(0, (-0.08, 0.49, 0.05))], "sole_l": [(0, (-50, 0, 0))], "ball_r": [(0, (0.08, 0.49, 0.05))], "sole_r": [(0, (-50, 0, 0))],
    **pointed(1, (0.060, 1.665, -0.390), (-0.10, 0.98, 0.16), (0.55, 0.0, -0.80)), "elbow_r": [(0, (0.70, -0.70, 0.05))], "curl": [(0, 0.9)],
    **pointed(-1, (-0.500, 1.430, -0.250), (-0.75, 0.10, -0.65), (-0.20, -0.97, -0.10)), "elbow_l": [(0, (-0.15, -0.95, 0.25))], "left_curl": [(0, 0.12)],
})

MOVES = {"ready": [READY, breathing(180)]}
