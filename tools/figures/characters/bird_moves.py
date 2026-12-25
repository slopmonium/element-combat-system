"""Moves of what flies. Its wings are front legs to kit/moves/prowling.py, which wants to know where each one ends. Here
one says instead how a wing is held, and it goes wherever the trunk goes. All of it is worked out for every frame, so
that a beat of the wings is an arc and never a straight line.

    body, lean      as in prowling.py
    wing            degrees: raised, then how far upper arm, forearm and hand are swept back, how far the hand is raised
                    further, and how far its front edge is up. All 0 is as it was modelled, stretched out
    wing_l          the same for the left one, where it does something else
    talons          metres that the heels are away from where they hang (right, up, back), and degrees that the feet are
                    swung ahead
    talons_l        the same for the left one, in the same words
    tips, toes      degrees that the ends of the wings are raised, and that the toes are spread. Negative ones clench

Every value belongs to the right side and is mirrored for the left."""
import numpy as np
from mathutils import Matrix, Vector

from kit.moves.poses import track, turned, turned_by
from kit.moves.prowling import THICK, carried

MIRROR = Matrix.Diagonal((-1, 1, 1))
STILL = {"body": (0, 0, 0), "lean": (0, 0, 0), "wing": (0,) * 6, "talons": (0,) * 4, "tips": (0,), "toes": (0,)}


def flown(beast, last, tracks, loop=False):
    """Keys for a Keyed. [tracks] are the parts above, each a list of (frame, value) and maybe HIT."""
    unknown = set(tracks) - set(STILL) - {"wing_l", "talons_l"}
    if unknown:
        raise ValueError(f"A bird has no {', '.join(sorted(unknown))}")
    at = {part: track([(key[0], np.atleast_1d(key[1]), *key[2:]) for key in tracks.get(part, [(0, rest)])], last, loop) for part, rest in STILL.items()}
    at |= {part: track(tracks[part], last, loop) for part in ("wing_l", "talons_l") if part in tracks}
    joints = {name: (Vector(joint.at), Vector(joint.to)) for name, joint in beast.skeleton([]).items()}
    keys = {part: [] for part in ("body", "lean", *(f"{part}_{side}" for part in ("hand", "sole_hand", "fingers", "foot", "sole_foot", "toes", "spur", "shoulder") for side in "rl"))}
    for frame in range(last + 1):
        now = {part: values[frame] for part, values in at.items()}
        body, lean = (tuple(float(each) for each in now[part]) for part in ("body", "lean"))
        keys["body"].append((frame, body))
        keys["lean"].append((frame, lean))
        for side in "rl":
            own = {part: now.get(f"{part}_l", now[part]) if side == "l" else now[part] for part in ("wing", "talons")}
            for paw, (further, turn) in (("hand", _wing(joints, own["wing"])), ("foot", _talons(joints, own["talons"]))):
                if side == "l":
                    further, turn = MIRROR @ further, MIRROR @ turn @ MIRROR
                place = carried(beast, f"{paw}_{side}", body, lean, further)[0]
                sole = tuple(turned_by(turned(lean) @ turn))
                sinking = THICK * beast.size * np.sin(np.radians(np.clip(-sole[0], 0, 90))) # prowling.py lifts paws that roll over their toes
                keys[f"{paw}_{side}"].append((frame, (place[0], place[1] - float(sinking), place[2])))
                keys[f"sole_{paw}_{side}"].append((frame, sole))
            keys[f"fingers_{side}"].append((frame, (0, 0, float(now["tips"][0]) * (1 if side == "r" else -1))))
            keys[f"toes_{side}"].append((frame, (float(now["toes"][0]), 0, 0)))
            keys[f"spur_{side}"].append((frame, (-float(now["toes"][0]), 0, 0)))
            keys[f"shoulder_{side}"].append((frame, (0, 0, 0)))
    return keys


def beating(first, period, up=50, down=-28, rounds=1, sweep=0):
    """Keys of a wing for strong beats that begin at the top. On its way up the wing is half folded."""
    beat = [(0.0, (up, 8, 0, 12, -8, 0)), (0.22, (up * 0.35, -8, -8, -5, 14, -14)), (0.45, (down, -12, -10, 5, 4, -6)), (0.70, (down * 0.1 + up * 0.18, 16, -6, 40, -22, 12))]
    return [(first + round((turn + share) * period), tuple(value + (sweep if 0 < i < 4 else 0) for i, value in enumerate(wing))) for turn in range(rounds) for share, wing in beat]


def bending(first, period, rounds=1, size=1.0):
    """Keys of the tips of the wings that go with it: the air bends them against the beat."""
    return [(first + round((turn + share) * period), (value * size,)) for turn in range(rounds) for share, value in ((0.0, -4), (0.24, 14), (0.47, 4), (0.72, -16))]


def bobbing(first, period, middle=(0, 0, 0), high=0.035, rounds=1):
    """Keys of the trunk that go with it: each beat lifts it."""
    return [(first + round((turn + share) * period), (middle[0], middle[1] + rise * high, middle[2])) for turn in range(rounds) for share, rise in ((0.08, -1), (0.55, 1))]


def _wing(joints, held):
    """How far the end of the right hand is from where it was modelled, and how the hand is turned, both seen from the trunk."""
    raised, arm, fore, hand, further, front = (float(each) for each in held)
    shoulder, elbow, wrist, knuckle = (joints[name][0] for name in ("arm_r", "fore_r", "hand_r", "fingers_r"))
    lifted = turned((0, 0, raised))
    turn = turned((0, 0, raised + further)) @ turned((front, 0, 0)) @ turned((0, -hand, 0))
    end = shoulder + lifted @ turned((0, -arm, 0)) @ (elbow - shoulder) + lifted @ turned((0, -fore, 0)) @ (wrist - elbow) + turn @ (knuckle - wrist)
    return end - knuckle, turn


def _talons(joints, held):
    """The same for the right foot."""
    aside, up, back, ahead = (float(each) for each in held)
    heel, ball = joints["foot_r"]
    turn = turned((ahead, 0, 0))
    return Vector((aside, up, back)) + turn @ (ball - heel) - (ball - heel), turn
