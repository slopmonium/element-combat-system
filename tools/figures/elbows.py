"""Moves arms out of each other's way, so that armoured arms go around each other and the chest.

An elbow can swing around the line from shoulder to hand. Where that is not enough, both hands
move a little together with the weapon they hold. For a whole move this finds the smoothest way
that keeps clear and stays near the old one."""
import numpy as np

import blade
import paths
from measures import FOREARM, PALM, UPPER_ARM

UPPER, FORE, HAND = 0.055, 0.058, 0.042 ## how thick each part of an arm is, with its plates
CHEST, CHEST_FROM, CHEST_TO = np.array([0.182, 0.150]), 0.08, 0.40 ## half-width and half-depth a forearm keeps out of, and heights above the torso's origin
SWINGS = np.radians(np.arange(-100, 101, 20))
SHIFTS = np.array([-0.10, -0.05, 0.0, 0.05, 0.10]) ## of the hands, along each axis
FARTHEST = UPPER_ARM + FOREARM + PALM - 0.01
CLEAR, SMOOTH = 4000.0, 0.45 ## how much keeping clear counts, and how much moving evenly
POINTS = np.linspace(0, 1, 7)


def clear(shoulders, elbows, hands, chests, held, aims, bodies):
    """Places by frame. The first three have a left and a right arm, chests are 4x4 turns that
    take the torso from its rest at the origin to its place, held says if both hands are on the
    weapon, aims are where it points and bodies what it must not touch, see blade.body. Gives
    the new elbows and how far the hands move."""
    count = len(hands)
    places = list(zip(shoulders, elbows, hands, chests, aims, bodies))
    # Hands only move around the time where swinging elbows is not enough.
    cost = np.stack([_crowding(*place, False) for place in places])
    stuck = np.array([cost[f].min() > 1e-5 and held[f] for f in range(count)])
    for f in range(count):
        if held[f] and stuck[max(f - 8, 0):f + 9].any():
            cost[f] = _crowding(*places[f], True)
    axes = [SWINGS / np.radians(20)] * 2 + [SHIFTS / 0.05] * 3
    choices = paths.best(paths.staying(axes, [0.012] * 2 + [0.08] * 3) + CLEAR * cost, axes, SMOOTH)
    swings, shifts = paths.softened(SWINGS[choices[:, :2]]), paths.softened(SHIFTS[choices[:, 2:]])
    bent = [[_bent(shoulders[f][side], elbows[f][side], hands[f][side] + shifts[f], swings[f, side]) for side in (0, 1)] for f in range(count)]
    return bent, shifts


def _bent(shoulder, elbow, hand, swing):
    """Where the elbow is, given where it was and how far it swings from there."""
    line = hand - shoulder
    length = min(np.linalg.norm(line), FARTHEST)
    line = line / np.linalg.norm(line)
    reached = (UPPER_ARM**2 + length**2 - (FOREARM + PALM) ** 2) / (2 * length)
    out = elbow - shoulder - line * np.dot(elbow - shoulder, line)
    out = out / np.linalg.norm(out) * np.sqrt(max(UPPER_ARM**2 - reached**2, 0))
    return shoulder + line * reached + out * np.cos(swing) + np.cross(line, out) * np.sin(swing)


def _crowding(shoulders, elbows, hands, chest, aim, body, shifting):
    """How deep parts go into each other, squared, for every choice."""
    result = np.full((len(SWINGS),) * 2 + (len(SHIFTS),) * 3, 1.0)
    still = np.zeros(3)
    for index in np.ndindex((len(SHIFTS),) * 3):
        shift = SHIFTS[list(index)]
        if not shifting and np.any(shift != still):
            continue
        moved = [hand + shift for hand in hands]
        far = sum(max(np.linalg.norm(moved[side] - shoulders[side]) - FARTHEST, 0) for side in (0, 1))
        left, right = (_arm(shoulders[side], elbows[side], moved[side]) for side in (0, 1))
        total = np.full((len(SWINGS),) * 2, float(far) ** 2 + blade.inside(moved[1], aim, body, 0.0))
        near, end = moved[1] + aim * 0.32, moved[1] + aim * blade.TO
        for i, (a, b, thick) in enumerate(left):
            for j, (c, d, other) in enumerate(right):
                if not i == j == 2: # hands may touch on the handle
                    total += np.clip(thick + other - paths.apart(a[:, None], b[:, None], c[None], d[None]), 0, None) ** 2
        for a, b, thick in left[:2]:
            total += (np.clip(thick + blade.HALF - paths.apart(a, b, near, end), 0, None) ** 2)[:, None]
        for a, b, thick in right[:2]:
            total += (np.clip(thick + blade.HALF - paths.apart(a, b, near, end), 0, None) ** 2)[None, :]
        result[(slice(None), slice(None), *index)] = total + _in_chest(left[1], chest)[:, None] + _in_chest(right[1], chest)[None, :]
    return result


def _arm(shoulder, elbow, hand):
    """Its three parts, for every swing."""
    bent = np.stack([_bent(shoulder, elbow, hand, swing) for swing in SWINGS])
    shoulder, hand = np.broadcast_to(shoulder, bent.shape), np.broadcast_to(hand, bent.shape)
    along = (hand - bent) / (FOREARM + PALM)
    wrist = hand - along * PALM
    return (shoulder, bent, UPPER), (bent, wrist, FORE), (wrist, wrist + along * 0.06, HAND)


def _in_chest(part, chest):
    a, b, _thick = part
    points = a[:, None] + (b - a)[:, None] * POINTS[None, :, None]
    own = (points - chest[:3, 3]) @ chest[:3, :3]
    depth = 1 - np.hypot(own[..., 0] / CHEST[0], own[..., 2] / CHEST[1])
    inside = (own[..., 1] > CHEST_FROM) & (own[..., 1] < CHEST_TO)
    return (np.where(inside, np.clip(depth, 0, None), 0).max(axis=1) * CHEST.mean()) ** 2
