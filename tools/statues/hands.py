"""Hands of stone: bones first, and flesh that melts over them."""
import numpy as np

from volumes import Ball, Joined, Tube, curve, unit

## Of a middle-sized hand, whose palm is about 2.4 wide: how wide it is from the knuckle to the tip.
FINGER = (0.40, 0.355, 0.375, 0.32, 0.32, 0.235)
THUMB = (0.52, 0.43, 0.45, 0.40, 0.29)
SIZES = (1.0, 1.05, 1.0, 0.86)


def finger(joints, nail, size=1.0, tone=0, widths=FINGER):
    """Along [joints], from the knuckle to the tip. [nail] is where its nail points."""
    joints = np.asarray(joints, float)
    line = curve(joints, len(widths))
    wide = np.array(widths) * size
    body = Tube(line, wide, tone, 0.0, steps=4)
    ahead = unit(line[-1] - line[-2])
    up = unit(np.asarray(nail, float) - ahead * np.dot(nail, ahead))
    side = np.cross(ahead, up)
    tip = line[-1]
    plate = Ball(tip - ahead * 0.05 * size + up * wide[-1] * 0.62, np.array([0.30, 0.215, 0.15]) * size, tone, 0.02, [ahead, side, up])
    # Where it bends, a finger is thicker.
    joint = [Ball(line[number], wide[number] * 1.10, tone, 0.10 * size) for number in (2,) if len(line) > 4]
    return Joined(body, *joint, plate, melt=0.12 * size)


def hand(wrist, wrist_wide, knuckles, fingers, thumb, back, nails, thumb_nail, size=1.0, tone=0):
    """[wrist] is where the arm ends, [back] where the back of the hand points. [fingers] are the joints
    beyond each knuckle, [thumb] all of them, beginning inside the palm."""
    wrist, back = np.asarray(wrist, float), unit(back)
    knuckles = np.asarray(knuckles, float)
    across = unit(knuckles[0] - knuckles[-1])
    bones = []
    for number, knuckle in enumerate(knuckles):
        begins = wrist + across * wrist_wide * (0.55 - 0.37 * number)
        halfway = (begins + knuckle) / 2 + back * 0.10 * size
        bones.append(Tube([begins, halfway, knuckle], np.array([0.56, 0.52, 0.42]) * size, tone, 0.45 * size))
    palm = Joined(*bones)
    # The ball of the thumb and that of the outer edge.
    outer = (wrist + knuckles[-1]) / 2 - back * 0.22 * size - across * 0.05 * size
    flesh = [Ball(outer, np.array([0.62, 0.62, 0.62]) * size, tone, 0.5 * size)]
    # Each knuckle stands out, and a sinew leads to it.
    bumps, sinews = [], []
    for number, knuckle in enumerate(knuckles):
        bumps.append(Ball(knuckle + back * 0.20 * size, 0.33 * size * SIZES[number], tone, 0.12 * size))
        toward = wrist + across * wrist_wide * (0.35 - 0.23 * number)
        sinews.append(Tube([knuckle + back * 0.40 * size, (knuckle * 0.55 + toward * 0.45) + back * 0.60 * size], np.array([0.13, 0.05]) * size, tone, 0.12 * size))
    digits = [finger(np.vstack([[knuckle], joints]), nail, size * each, tone) for knuckle, joints, nail, each in zip(knuckles, fingers, nails, SIZES)]
    # Fingers lie side by side: they join the palm, but not each other.
    row = Joined(*digits, melt=0.16 * size)
    for digit in digits[1:]:
        digit.melt = 0.05 * size
    whole = finger(thumb, thumb_nail, size, tone, THUMB)
    whole.melt = 0.42 * size
    return Joined(palm, *flesh, *bumps, *sinews, row, whole, melt=0.05 * size)
