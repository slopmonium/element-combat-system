"""Turns moves read by read_moves.gd into actions for the controls, one for each move.

Blows become pose markers named "blow". The ground covered by a walk or run cycle is kept in
the action's property "stride", in metres, and "loop" says whether it repeats."""
import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

import blade
import curves
import elbows
import measures
from controls import BOTH, SECOND

## The game's axes in Blender. See model.to_blender.
TURN = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
BACK = TURN.inverted()
PLACE, ANGLE = 0.006, 0.012 ## how far curves may be off: metres, and about two degrees
BLOW = "blow"
AHEAD, UP = Vector((0, 0, -1)), Vector((0, 1, 0))
WRIST_IN, WRIST_OUT, ROLL = np.radians(24), np.radians(34), np.radians(85)


def carry(rig, bulk, moves, follow_ups=None):
    """[moves] are changed on the way, so that nobody runs into their own weapon or arms. A
    follow-up is a move that only comes after another, by name: that one and the frame it is cut
    at. It then starts from there, instead of from the ready pose."""
    for title, (before, frame) in (follow_ups or {}).items():
        if title in moves and before in moves:
            _begin_from(moves[title], moves[before]["frames"][frame])
    rig.animation_data_create()
    for title, move in moves.items():
        action = bpy.data.actions.new(title)
        action.use_fake_user, action.id_root = True, "OBJECT"
        action["loop"] = move["loop"]
        if "stride" in move:
            action["stride"] = move["stride"]
        for frame in move["blows"]:
            action.pose_markers.new(BLOW).frame = frame
        frames = move["frames"] if len(move["frames"]) > 1 else move["frames"] * 2
        if len(frames) > 2:
            _lead_weapon_around(frames, bulk)
        _write(action, _channels(rig, bulk, frames), move["keys"], move["loop"])
        action.use_frame_range, action.frame_start, action.frame_end = True, 0, len(frames) - 1
        action.use_cyclic = move["loop"]


def _write(action, channels, keys, loop):
    for (bone, kind), values in channels.items():
        values = np.array(values)
        if kind == "rotation_quaternion":
            for frame in range(1, len(values)): # both signs mean the same turn
                if np.dot(values[frame], values[frame - 1]) < 0:
                    values[frame] *= -1
        # Even what stays at rest gets a key, or it would keep what another action did.
        still = np.abs(values - values[0]).max() < 1e-4
        chosen = [0] if still else curves.fit(values, keys, ANGLE if kind == "rotation_quaternion" else PLACE)
        path = f'pose.bones["{bone}"]' + (f'["{BOTH}"]' if kind == BOTH else f".{kind}")
        curves.write(action, path, bone, values, chosen)


def _channels(rig, bulk, frames):
    """What each control does in each frame, compared with where its parent takes it."""
    at = {name: Vector(place) for name, place in measures.origins(bulk).items()}
    result, reader = {}, {side: _Hand(sign) for sign, side in measures.SIDES}
    last_free = None
    arms = _arms(bulk, frames)
    for index, frame in enumerate(frames):
        place = {name: _placed(value) for name, value in frame.items() if name != "hold"}
        for _sign, side in measures.SIDES:
            place[f"hand_{side}"].translation += arms[index]["shift"]
        both = frame["hold"]
        pose = _Pose(rig, result)
        pose.keep("ctl_root", Matrix())
        pose.put("ctl_body", _moved(place["root"], Vector((0, 0.85, 0))))
        pose.put("ctl_hips", _moved(place["hips"], Vector((0, measures.HIP_HEIGHT, 0))))
        body, hips, chest = (place[name].to_3x3() for name in ("root", "hips", "chest"))
        waist_at = place["hips"] @ Vector((0, 0.05, 0))
        pose.keep("help_chest", _about(body, Vector((0, 0.97, 0)), waist_at))
        pose.turn("ctl_chest", _about(chest, Vector((0, 0.97, 0)), waist_at))
        pose.keep("help_head", _about(body, Vector((0, 1.40, 0)), Vector()))
        pose.turn("ctl_head", _about(place["head"].to_3x3(), Vector((0, 1.40, 0)), Vector()))
        weapon = _moved(place["hand_r"], at["grip_r"])
        second = weapon.copy()
        for sign, side in measures.SIDES:
            foot = place[f"foot_{side}"]
            pose.put(f"ctl_foot_{side}", _moved(foot, at[f"foot_{side}"]))
            ankle, root = foot.translation, place["hips"] @ Vector((0.085 * bulk * sign, -0.02, 0))
            toward = (hips @ AHEAD + foot.to_3x3() @ AHEAD).normalized() + body @ UP * 0.15
            knee = (root + ankle) / 2 + _aside(toward, ankle - root) * 0.5
            pose.move(f"ctl_knee_{side}", knee - (at[f"shin_{side}"] + Vector((0, 0, -0.50))))
            _bend_toes(pose, side, foot)

            grip = place[f"hand_{side}"]
            shoulder, elbow = arms[index][side]
            pole = (shoulder + grip.translation) / 2 + _aside(elbow - shoulder, grip.translation - shoulder) * 0.5
            pose.move(f"ctl_elbow_{side}", pole - (at[f"fore_{side}"] + Vector((0, 0, 0.45))))
            held = _moved(grip, at[f"grip_{side}"])
            if side == "l":
                if both < 0.999 or last_free is None:
                    last_free = held
                pose.put("ctl_hand_l", last_free)
                pose.note("ctl_hand_l", BOTH, (both,))
                if both > 0.001: # where the constraint takes it
                    held = _between(held, second @ Matrix.Translation(at["grip_r"] + Vector((0, 0, SECOND)) - at["grip_l"]), both)
                pose.keep("ctl_hand_l", held)
            else:
                pose.put("ctl_hand_r", held)
            fist = reader[side].hold(shoulder, elbow, grip.translation, -grip.to_3x3().col[2])
            pose.turn(f"ctl_grip_{side}", _about(fist, at[f"grip_{side}"], Vector()))
            _raise_shoulder(pose, side, sign, chest.inverted() @ (grip.translation - shoulder))
            _open(pose, side, sign, 1 - both if side == "l" else 0.0)
    return result


def _begin_from(move, start):
    """Up to its first key the move goes evenly from another pose."""
    first = next(key for key in move["keys"] if key > 0)
    end = move["frames"][first]
    for frame in range(first):
        share = _smooth(0, first, frame)
        move["frames"][frame] = {name: value + (end[name] - value) * share if name == "hold"
                                 else _listed(np.array(_between(_placed(value), _placed(end[name]), share))) for name, value in start.items()}


def _lead_weapon_around(frames, bulk):
    """The left hand goes along if it holds the weapon too."""
    weapons = [np.array(_placed(frame["hand_r"])) for frame in frames]
    for frame, old, new in zip(frames, weapons, blade.clear(weapons, _bodies(bulk, frames))):
        if new is old:
            continue
        frame["hand_r"] = _listed(new)
        left = np.array(_placed(frame["hand_l"]))
        along = new @ np.linalg.inv(old) @ left
        frame["hand_l"] = _listed(np.array(_between(Matrix(left), Matrix(along), frame["hold"])))


def _bodies(bulk, frames):
    return [blade.body(bulk, {name: np.array(_placed(value)) for name, value in frame.items() if name != "hold"}) for frame in frames]


def _listed(place):
    turn = Matrix(place).to_quaternion()
    return [*map(float, place[:3, 3]), turn.x, turn.y, turn.z, turn.w]


def _arms(bulk, frames):
    """Where shoulders and elbows are in each frame and how far the hands move, with the arms
    clear of each other."""
    shoulders, middles, hands, chests = [], [], [], []
    for frame in frames:
        chest = _placed(frame["chest"])
        shoulders.append([np.array(chest @ Vector((0.158 * bulk * sign, 0.40, 0))) for sign, _side in measures.SIDES])
        middles.append([np.array(frame[f"elbow_{side}"][:3]) for _sign, side in measures.SIDES])
        hands.append([np.array(frame[f"hand_{side}"][:3]) for _sign, side in measures.SIDES])
        chests.append(np.array(chest))
    if len(frames) > 2:
        middles, shifts = elbows.clear(shoulders, middles, hands, chests, [frame["hold"] > 0.5 for frame in frames],
                                         [-np.array(_placed(frame["hand_r"]))[:3, 2] for frame in frames], _bodies(bulk, frames))
    else:
        shifts = np.zeros((len(frames), 3))
    sides = list(enumerate(side for _sign, side in measures.SIDES))
    return [{"shift": Vector(shifts[f])} | {side: (Vector(shoulders[f][i]), Vector(middles[f][i])) for i, side in sides} for f in range(len(frames))]


class _Pose:
    """One frame. Remembers where controls are, so that their children can be put in place."""

    def __init__(self, rig, channels):
        self.rig, self.channels, self.at = rig, channels, {}

    def note(self, bone, kind, value):
        self.channels.setdefault((bone, kind), []).append(tuple(value))

    def keep(self, bone, moved):
        """Where a bone is, given how the game's axes move it from its rest. Writes nothing."""
        self.at[bone] = TURN @ moved @ BACK @ self.rig.data.bones[bone].matrix_local

    def _own(self, bone):
        rest, parent = self.rig.data.bones[bone].matrix_local, self.rig.data.bones[bone].parent
        return (self.at[parent.name] @ parent.matrix_local.inverted() @ rest).inverted() @ self.at[bone]

    def put(self, bone, moved):
        self.turn(bone, moved)
        self.note(bone, "location", self._own(bone).translation)

    def turn(self, bone, moved):
        self.keep(bone, moved)
        self.note(bone, "rotation_quaternion", self._own(bone).to_quaternion())

    def move(self, bone, offset):
        self.keep(bone, Matrix.Translation(offset))
        self.note(bone, "location", self._own(bone).translation)

    def bend(self, bone, axis, degrees):
        """Turns a joint about one of the game's axes, as seen at rest."""
        rest = self.rig.data.bones[bone].matrix_local.to_3x3()
        about = rest.inverted() @ (TURN.to_3x3() @ Vector(axis))
        self.note(bone, "rotation_quaternion", Quaternion(about, np.radians(degrees)))


class _Hand:
    """Finds how a fist lies around a handle. The wrist bends a little, the handle lies across
    the palm, and the forearm rolls for the rest, never jumping from one side to the other."""

    def __init__(self, sign):
        self.sign, self.rolled = sign, 0.0

    def hold(self, shoulder, elbow, grip, aim):
        fore, upper = (grip - elbow).normalized(), (elbow - shoulder).normalized()
        hinge = upper.cross(fore)
        hinge = hinge.normalized() if hinge.length > 0.02 else Vector((1, 0, 0))
        wanted = fore.cross(aim)
        sure = float(np.clip((wanted.length - 0.12) / 0.4, 0, 1))
        if wanted.length > 0.001:
            roll = np.arctan2(hinge.cross(wanted).dot(fore), hinge.dot(wanted))
            roll += np.round((self.rolled - roll) / (2 * np.pi)) * 2 * np.pi
            self.rolled += (roll - self.rolled) * sure
        side = Quaternion(fore, float(np.clip(self.rolled, -ROLL, ROLL))) @ hinge
        across = side.cross(fore) # where a handle points that is held at a right angle
        lean = np.pi / 2 - fore.angle(aim)
        bent = float(np.clip(lean * 0.45, -WRIST_IN, WRIST_OUT))
        down, out = fore * np.cos(bent) - across * np.sin(bent), across * np.cos(bent) + fore * np.sin(bent)
        return Matrix((side, -down, -out)).transposed()


def _placed(value):
    x, y, z, a, b, c, w = value
    return Matrix.Translation((x, y, z)) @ Quaternion((w, a, b, c)).to_matrix().to_4x4()


def _moved(place, origin):
    """What takes something from its rest at [origin] to a place."""
    return place @ Matrix.Translation(-origin)


def _about(basis, origin, to):
    return Matrix.Translation(to) @ basis.to_4x4() @ Matrix.Translation(-origin)


def _aside(direction, line):
    line = line.normalized()
    return (direction - line * direction.dot(line)).normalized()


def _between(a, b, share):
    turn = a.to_quaternion().slerp(b.to_quaternion(), share)
    return Matrix.Translation(a.translation.lerp(b.translation, share)) @ turn.to_matrix().to_4x4()


def _smooth(low, high, value):
    share = np.clip((value - low) / (high - low), 0, 1)
    return float(share * share * (3 - 2 * share))


def _bend_toes(pose, side, foot):
    """Toes stay on the ground while the heel comes up."""
    pitch = np.degrees(np.arcsin(np.clip((foot.to_3x3() @ AHEAD).y, -1, 1)))
    ball = (foot @ Vector((0, -0.040, -0.085))).y
    pose.bend(f"toes_{side}", (1, 0, 0), max(-pitch, 0) * 0.8 * (1 - _smooth(0.03, 0.12, ball)))


def _raise_shoulder(pose, side, sign, reach):
    """The shoulder goes along with an arm that reaches up or forward."""
    up, forward = 24 * _smooth(-0.15, 0.55, reach.y), 16 * _smooth(0.15, 0.6, -reach.z) - 10 * _smooth(0.1, 0.5, reach.z)
    turn = Quaternion((0, 0, 1), np.radians(up * sign)) @ Quaternion((0, 1, 0), np.radians(forward * sign))
    pose.bend(f"shoulder_{side}", turn.axis, np.degrees(turn.angle))


def _open(pose, side, sign, share):
    """A hand that holds nothing is relaxed."""
    for joint, degrees in (("fingers", 48), ("tips", 62)):
        pose.bend(f"{joint}_{side}", (0, 0, 1), degrees * sign * share)
    pose.bend(f"thumb_{side}", (0, 0, 1), -28 * sign * share)
