"""Keeps a long weapon out of the body of whoever swings it.

Between two poses a weapon takes the short way, which can lead through a shoulder. Here it is
turned, and moved a little, just enough to go around. Blows hardly change, as nothing is in
their way."""
import numpy as np

import paths
from measures import HIP_HEIGHT

FROM, TO, HALF = 0.20, 1.38, 0.03 ## the part of the weapon that counts, from the hand, and how thick it is
TURNS = np.radians(np.arange(-75, 76, 25))
SHIFTS = np.array([-0.08, 0.0, 0.08])
CLEAR, SMOOTH, MARGIN = 6000.0, 0.15, 0.03


def clear(weapons, bodies):
    """[weapons] are 4x4 places of the right hand's item, which points along -Z. Gives new ones."""
    axes = [TURNS / np.radians(25)] * 2 + [SHIFTS / 0.04] * 3
    turned = [[_about_y(yaw) @ _about_x(pitch) for pitch in TURNS] for yaw in TURNS]
    shifts = np.stack(np.meshgrid(SHIFTS, SHIFTS, SHIFTS, indexing="ij"), axis=-1)
    stay = paths.staying(axes, [0.06, 0.06, 0.04, 0.04, 0.04])
    cost = np.empty((len(weapons), len(TURNS), len(TURNS), *shifts.shape[:3]))
    for index, (weapon, body) in enumerate(zip(weapons, bodies)):
        aims = np.einsum("yxij,j->yxi", np.array(turned), -weapon[:3, 2])
        hands = weapon[:3, 3] + shifts
        cost[index] = stay + CLEAR * inside(hands[None, None], aims[:, :, None, None, None], body)
    if all(frame.flat[np.argmin(stay)] < 1e-6 for frame in cost):
        return weapons
    chosen = paths.best(cost, axes, SMOOTH)
    turns, moves = paths.softened(TURNS[chosen[:, :2]]), paths.softened(SHIFTS[chosen[:, 2:]])
    result = []
    for weapon, (yaw, pitch), move in zip(weapons, turns, moves):
        new = weapon.copy()
        new[:3, :3] = _about_y(yaw) @ _about_x(pitch) @ weapon[:3, :3]
        new[:3, 3] += move
        result.append(new)
    return result


def inside(hands, aims, body, margin=MARGIN):
    """How deep a weapon is in any part of the body, squared."""
    start, end = np.broadcast_arrays(hands + aims * FROM, hands + aims * TO)
    return sum(np.clip(thick + HALF + margin - paths.apart(start, end, a, b, 15), 0, None) ** 2 for a, b, thick in body)


def body(bulk, place):
    """The solid parts in one frame, as lines with a thickness. [place] has the joints."""
    def held(joint, origin):
        return lambda *at: (place[joint] @ np.array([*(np.array(at) - origin), 1.0]))[:3]
    chest, head, hips = held("chest", (0, HIP_HEIGHT + 0.05, 0)), held("head", (0, HIP_HEIGHT + 0.52, 0)), held("hips", (0, HIP_HEIGHT, 0))
    side, leg = 0.158 * bulk, 0.085 * bulk
    parts = [
        (chest(-0.05, 1.32, 0), chest(0.05, 1.32, 0), 0.105), (chest(-0.04, 1.18, 0), chest(0.04, 1.18, 0), 0.105), (chest(0, 1.41, 0), chest(0, 1.47, 0), 0.060),
        (chest(-side, 1.38, 0), chest(-side, 1.35, 0), 0.105), (chest(side, 1.38, 0), chest(side, 1.35, 0), 0.105),
        (head(0, 1.53, 0), head(0, 1.64, 0.01), 0.120), (head(0, 1.70, 0.10), head(0, 1.72, 0.13), 0.050), (hips(-0.04, 0.96, 0), hips(0.04, 0.96, 0), 0.115),
    ]
    for sign, name in ((-1, "l"), (1, "r")):
        knee, foot = place[f"knee_{name}"][:3, 3], place[f"foot_{name}"][:3, 3]
        parts += [(hips(leg * sign, HIP_HEIGHT - 0.02, 0), knee, 0.090), (knee, foot, 0.065)]
    return parts


def _about_y(angle):
    c, s = np.cos(angle), np.sin(angle)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def _about_x(angle):
    c, s = np.cos(angle), np.sin(angle)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
