"""Lines of a face as seen from the front, in metres from the chin: lids, brows and mouth. Those
of the eye are for her right side, at +X."""
from dataclasses import dataclass

import numpy as np

from kit.shapes.form import curve
from modelled_face.expression import CALM

EYE = np.array([0.0362, 0.0838])
MOUTH = np.array([0.0, 0.0302])
MM = 0.001
UPPER_COUNT, LOWER_COUNT = 23, 17 ## points of each lid, corners included
LIP_COUNT = 9 ## of each half lip, from the middle to the corner

## From the inner to the outer corner, in millimetres from the middle of the eye.
UPPER = [(-18.2, -5.6), (-16.4, 0.4), (-11.8, 6.8), (-4.4, 10.7), (4.6, 11.3), (12.6, 9.0), (17.6, 4.6), (20.2, 0.4)]
LOWER = [(-18.2, -5.6), (-14.6, -9.4), (-8.0, -12.4), (0.5, -13.4), (8.6, -12.2), (15.0, -7.8), (20.2, 0.4)]
SHUT = [(-18.2, -5.0), (-14.6, -8.0), (-8.0, -10.8), (0.5, -11.8), (8.6, -10.6), (14.8, -7.0), (20.0, -1.6)]
LAUGH = [(-18.0, -7.5), (-14.6, -3.4), (-8.0, 0.8), (0.5, 2.4), (8.6, 1.0), (14.8, -3.0), (19.6, -7.6)]


def evenly(points, count):
    """[count] points along a smooth line, equally far apart."""
    line = curve(points, 200)
    along = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))])
    at = np.linspace(0, along[-1], count)
    return np.stack([np.interp(at, along, line[:, i]) for i in range(line.shape[1])], axis=1)


def lids(face=CALM):
    """Upper and lower lid, each from the inner to the outer corner."""
    upper, lower = evenly(UPPER, UPPER_COUNT), evenly(LOWER, LOWER_COUNT)
    line = np.array(SHUT) * (1 - face.laughing) + np.array(LAUGH) * face.laughing
    shut_up, shut_low = evenly(line, UPPER_COUNT), evenly(line, LOWER_COUNT)
    middle_up = np.sin(np.linspace(0, np.pi, UPPER_COUNT))[:, None]
    middle_low = np.sin(np.linspace(0, np.pi, LOWER_COUNT))[:, None]
    upper = upper + (shut_up - upper) * np.maximum(0.26 * face.droop * middle_up ** 0.7, face.closed)
    if face.droop < 0:
        upper = upper + (0, -2.6 * face.droop) * middle_up
    lower = lower + (shut_low + (0, -0.5) - lower) * face.closed + (0, 6.0 * face.raised * (1 - face.closed)) * middle_low
    return EYE + upper * MM, EYE + lower * MM


def brow(face=CALM, count=15):
    """From the inner end outward."""
    line = np.array([(-19.5, 24.2), (-9.0, 26.6), (4.0, 29.0), (15.0, 29.4), (25.0, 26.4)]) * MM
    share = np.linspace(0, 1, len(line))
    line[:, 1] += face.brow_in * (1 - share) ** 1.3 + face.brow_out * share
    line[:, 0] -= face.knit * (1 - share)
    return EYE + evenly(line, count)


@dataclass(frozen=True)
class Lips:
    """Edges of the opening, from the middle to her right corner."""
    upper: np.ndarray
    lower: np.ndarray


def lips(face=CALM):
    share = np.linspace(0, 1, LIP_COUNT)
    wide = 0.0093 + face.wide
    x = wide * np.sin(share * np.pi / 2)
    round_ = np.sqrt(np.clip(1 - share ** 1.7, 0, 1))
    lift = face.corners * share ** 2 - face.corners * 0.35 * (1 - share ** 2)
    bow = 0.00035 * np.sin(share * np.pi) - 0.0002 * (1 - share)
    top = 0.00046 * round_ + bow + lift + face.open * 0.18 * round_
    low = -0.00054 * round_ + bow + lift - face.open * 0.92 * round_
    return Lips(MOUTH + np.stack([x, top], 1), MOUTH + np.stack([x, low], 1))
