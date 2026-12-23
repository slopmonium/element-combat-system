"""Keeps weapons from spinning, and fists from jumping around the handle:

    blender -b art/figures/verity.blend -P tools/figures/roll.py -- [move ...]

A blade with two equal edges looks the same after half a turn, so of two such poses the closer
one is right. In a blow it turns until its edge leads, and otherwise no more than it must. A fist lies on the handle as the forearm wants, which can change at once when the arm
passes along the weapon: it takes its time instead. All of this is measured as seen from
outside."""
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Quaternion

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import paths
from sheet import Sheet, at_rest, placed

HALF, FULL = np.pi, 2 * np.pi ## after which a weapon and a fist look the same
STEP = np.radians(4)
TIP = 1.4 ## how far the tip is from the hand, in metres
SLOW, FAST = 10.0, 30.0 ## metres a second: from where on the edge of a blow counts, and counts fully
AROUND = 7 ## frames before and after a blow
EDGE, OTHERWISE, END = 50.0, 0.05, 1000.0 ## how much the edge counts in a blow, and the old angle outside of it and where moves meet
WEAPON_SMOOTH, FIST_SMOOTH = 40.0, 14.0
CONTROLS = ("ctl_hand_r", "ctl_hand_l", "ctl_grip_r", "ctl_grip_l")


def calm(rig, action):
    """Changes the roll of the weapon and of both fists. Gives how far the weapon and the right
    fist roll, before and after, by frame and in degrees."""
    sheet = Sheet(rig, action)
    with at_rest(rig):
        places = _places(rig, sheet)
        weapon, right, left = (_seen(places, *what) for what in (("ctl_hand_r", 0), ("ctl_grip_r", 0), ("ctl_grip_l", 0)))
        leading, count = _edge(places, sheet)
        new_weapon = _smoothed(np.where(count > OTHERWISE, weapon + _folded(leading, HALF), weapon), HALF, count, WEAPON_SMOOTH, sheet.loops)
        new_right = _smoothed(right, FULL, _fist_weights(np.ones(len(sheet))), FIST_SMOOTH, sheet.loops)
        new_left = _smoothed(left, FULL, _fist_weights(sheet.values("ctl_hand_l", "both")[:, 0]), FIST_SMOOTH, sheet.loops)
        turns = sheet.values("ctl_hand_r", "rotation_quaternion")
        for row in range(len(sheet)):
            turns[row] = Quaternion(turns[row]) @ Quaternion((0, 1, 0), new_weapon[row] - weapon[row])
        for row, place in enumerate(_places(rig, sheet)): # the weapon carries the fists, so they are put back
            for side, turn in (("r", new_right[row] - right[row]), ("l", new_left[row] - left[row])):
                rest, held = rig.data.bones, place[f"ctl_hand_{side}"]
                own = held @ rest[f"ctl_hand_{side}"].matrix_local.inverted() @ rest[f"ctl_grip_{side}"].matrix_local
                wanted = Matrix.Rotation(turn, 3, held.to_3x3().col[1]) @ places[row][f"ctl_grip_{side}"].to_3x3()
                sheet.values(f"ctl_grip_{side}", "rotation_quaternion")[row] = (own.to_3x3().inverted() @ wanted).to_quaternion()
    for bone in ("ctl_hand_r", "ctl_grip_r", "ctl_grip_l"):
        sheet.write(bone, "rotation_quaternion")
    return [np.degrees(angles) for angles in (weapon, new_weapon, right, new_right)]


def _places(rig, sheet):
    result = []
    for row in range(len(sheet)):
        sheet.show(row)
        result.append({name: Matrix(place) for name, place in zip(CONTROLS, placed(rig, CONTROLS))})
    return result


def _seen(places, bone, column):
    """How far something rolls about the weapon on its way. The bones of hands point along it."""
    total, last = [0.0], None
    for place in places:
        aim = place["ctl_hand_" + bone[-1]].to_3x3().col[1].normalized()
        side = place[bone].to_3x3().col[column]
        side = (side - aim * side.dot(aim)).normalized()
        if last:
            kept = last[0].rotation_difference(aim) @ last[1]
            total.append(total[-1] + np.arctan2(kept.cross(side).dot(aim), kept.dot(side)))
        last = aim, side
    return np.array(total)


def _smoothed(old, period, weights, smooth, loops):
    """The smoothest angles that are the old ones, give or take whole periods, as far as the
    weights ask for it."""
    if np.ptp(old) < STEP:
        return old
    choices = np.arange(np.floor((old.min() - period) / STEP), np.ceil((old.max() + period) / STEP)) * STEP
    cost = weights[:, None] * _folded(choices[None] - old[:, None], period) ** 2 + 1e-5 * choices[None] ** 2
    chosen = choices[paths.best(cost, [choices / STEP], smooth * STEP**2)[:, 0]]
    near = chosen + _folded(old - chosen, period) # the old angle, by the period that was chosen
    count = len(old)
    even = np.diff(np.eye(count), axis=0)
    result = np.linalg.solve(np.diag(weights) + smooth * even.T @ even, weights * near)
    return result + (result[0] - result[-1]) * np.linspace(0, 1, count) if loops else result


def _folded(angle, period):
    return (angle + period / 2) % period - period / 2


def _edge(places, sheet):
    """How far the weapon would have to roll for its edge to lead, and how much that counts."""
    hands = np.array([place["ctl_hand_r"] for place in places])
    ways = np.gradient(hands @ (0, TIP, 0, 1), axis=0)[:, :3] if len(hands) > 2 else np.zeros((len(hands), 3))
    for blow in sheet.blows: # where it stops, it still goes the way it came
        ways[blow - sheet.first] = (hands[blow - sheet.first] - hands[blow - sheet.first - 1])[:3] @ (0, TIP, 0, 1)
    edges, aims = hands[:, :3, 0], hands[:, :3, 1]
    leading = np.arctan2((np.cross(edges, ways) * aims).sum(1), (edges * ways).sum(1))
    share = np.clip((np.linalg.norm(ways, axis=1) * bpy.context.scene.render.fps - SLOW) / (FAST - SLOW), 0, 1)
    near = np.zeros(len(hands))
    for blow in sheet.blows:
        near[max(blow - sheet.first - AROUND, 0):blow - sheet.first + AROUND + 1] = 1
    weights = OTHERWISE + EDGE * share**2 * (3 - 2 * share) * near
    leading[[0, -1]], weights[[0, -1]] = 0.0, END
    return leading, weights


def _fist_weights(holding):
    """A hand that holds nothing stays as it is."""
    weights = np.where(holding > 0.5, 1.0, END)
    weights[[0, -1]] = END
    return weights


if __name__ == "__main__" and "--" in sys.argv:
    skeleton = next(thing for thing in bpy.data.objects if thing.type == "ARMATURE")
    for title in sys.argv[sys.argv.index("--") + 1:] or [action.name for action in bpy.data.actions]:
        told = [f"{np.abs(np.diff(angles)).sum():.0f} ({np.abs(np.diff(angles)).max():.0f})" for angles in calm(skeleton, bpy.data.actions[title])]
        print("{}: the weapon rolled {} and now {}, the fist {} and now {} degrees (at most in a frame)".format(title, *told))
    bpy.ops.wm.save_mainfile(compress=True)
