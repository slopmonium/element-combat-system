"""Hands closed around a handle, in the coordinates of the forearm. The handle runs along Z
where the arm ends, with the thumb toward -Z."""
import numpy as np

from form import Form, curve, sweep
from patch import Pattern, wrap
from measures import FOREARM, PALM
from piece import Piece, pair
from skin import HAND, THUMB, finger

GRIP = np.array([0.0, -FOREARM - PALM, 0.0])
SIX = [(np.cos(a), np.sin(a)) for a in np.linspace(0, 2 * np.pi, 7, endpoint=False)]


def gauntlets(bulk, handle=0.018):
    """Gloves with a steel back and steel over the fingers."""
    curl = finger(0.158 * bulk)
    fingers, plates = Form(), Form()
    for index, (z, size) in enumerate([(-0.030, 1.0), (-0.0105, 1.06), (0.0090, 1.0), (0.0275, 0.86)]):
        fingers.merge(_finger(z, size, handle, "leather", 1.0 - 0.05 * (index % 2)))
        plates.merge(_knuckle(z, size, handle))
    return pair(
        Piece(_palm("leather"), "fore_r", HAND), Piece(_thumb("leather", handle), "fore_r", THUMB), Piece(fingers, "fore_r", curl),
        Piece(_back(), "fore_r", HAND, "plate"), Piece(plates, "fore_r", curl, "plate"))


def _around_grip(degrees, reach, z):
    """0 is the back of the hand, -90 beyond the handle, -180 the palm."""
    angle = np.radians(degrees)
    return GRIP + np.stack(np.broadcast_arrays(np.cos(angle) * reach, np.sin(angle) * reach, z), axis=-1)


def _finger(z, size, handle, stuff, shade):
    thick = 0.0102 * size
    degrees = np.linspace(12, -222, 10)
    path = _around_grip(degrees, handle + thick * 0.95, z + 0.002 * np.sin(np.radians(degrees)))
    # Fuller between the joints than at them.
    widths = thick * np.interp(np.linspace(0, 11, 10), [0, 1, 2, 4, 5, 7, 8, 9, 10, 11], [0.6, 1.0, 1.08, 0.94, 1.04, 0.92, 0.98, 0.92, 0.74, 0.3])
    return sweep(path, widths, stuff, (0, 0, 1), 1.0, SIX, shade)


def _thumb(stuff, handle):
    path = curve([(-0.004, -0.238, -0.018), (-0.024, -0.256, -0.037), (-handle - 0.018, -0.280, -0.038), (-handle - 0.0185, -0.303, -0.024), (-handle - 0.014, -0.316, -0.014)], 9)
    return sweep(path, np.array([0.006, 0.0125, 0.0135, 0.0125, 0.0118, 0.0122, 0.0112, 0.0085, 0.003]), stuff, (-1, 0, -0.3), 0.92, SIX)


def _palm(stuff):
    path = curve([(0.0, -0.212, 0.0), (0.004, -0.235, 0.0), (0.014, -0.262, 0.0), (0.020, -0.288, 0.0), (0.020, -0.302, 0.0)], 7)
    return sweep(path, [0.022, 0.026, 0.031, 0.037, 0.040, 0.038, 0.026], stuff, (1, 0, 0), 0.40, SIX)


def _back():
    """A plate from the wrist to the knuckles."""
    def surface(across, along):
        bulge = np.sqrt(np.clip(1 - (across * 0.80) ** 2, 0, 1))
        x = np.interp(along, [0, 0.45, 1], [0.018, 0.028, 0.037]) * (0.45 + 0.55 * bulge) + 0.002
        return np.stack([x, -0.218 - along * 0.066 - 0.010 * (1 - across**2) * along, across * np.interp(along, [0, 1], [0.026, 0.040])], axis=-1)
    stuff = lambda across, along: "trim" if along > 0.86 else "metal"
    return wrap(Pattern(np.linspace(-1, 1, 7), np.array([0, 0.3, 0.6, 0.86, 1.0]), stuff), surface, 0.004, back=False)


def _knuckle(z, size, handle):
    """Two plates that follow the finger around the handle."""
    form = Form()
    for start, end in (4, -40), (-46, -92):
        def surface(across, along):
            degrees = start + (end - start) * along
            lean = np.radians(across * 74)
            thick = 0.0128 * size
            return _around_grip(degrees, handle + 0.0095 * size + np.cos(lean) * thick, z + np.sin(lean) * thick * 0.92)
        form.merge(wrap(Pattern(np.linspace(-1, 1, 5), np.linspace(0, 1, 3), "metal"), surface, 0.002, back=False))
    return form
