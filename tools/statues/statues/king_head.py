"""The head of the fallen king, upright, with the face toward -Z. Tone 1 is hair and lips, tone 2 the band
on which his crown sat."""
import numpy as np

from statue_plan import Statue
from volumes import Ball, Broken, Carved, Joined, Loft, Tube, both

STONE, HAIR, BAND = 0, 1, 2


def _face():
    skull = Ball((0, 3.95, 0.15), (2.08, 2.45, 2.35), STONE)
    jaw = Ball((0, 2.0, -0.50), (1.50, 1.75, 1.62), STONE, 0.9)
    chin = Ball((0, 0.95, -1.60), (0.62, 0.50, 0.50), STONE, 0.6)
    neck = Tube([(0, -1.4, 0.35), (0, 0.6, 0.25), (0, 2.0, 0.2)], [1.62, 1.45, 1.4], STONE, 0.5)
    cheek = both(Ball((1.12, 2.92, -1.48), (0.62, 0.50, 0.55), STONE, 0.1))
    cheek.melt = 0.6
    brow = both(Tube([(0.10, 4.02, -2.22), (0.75, 4.18, -2.18), (1.50, 3.98, -1.70), (1.80, 3.6, -1.2)], [0.24, 0.30, 0.25, 0.12], STONE, 0.1))
    brow.melt = 0.35
    socket = both(Ball((0.86, 3.47, -2.42), (0.62, 0.36, 0.50), STONE, 0.1))
    socket.melt = 0.35
    face = Carved(Joined(skull, jaw, chin, neck, cheek, brow), socket)
    # Closed eyes: a round lid over each, and the line in which it meets the lower one.
    lid = both(Ball((0.84, 3.46, -1.72), (0.50, 0.42, 0.46), STONE, 0.1))
    lid.melt = 0.10
    line = both(Tube([(0.36, 3.32, -2.12), (0.62, 3.22, -2.22), (0.95, 3.21, -2.20), (1.34, 3.36, -1.92)], [0.045, 0.075, 0.075, 0.04], STONE, 0.05))
    nose = Joined(
        Tube([(0, 4.05, -2.18), (0, 3.45, -2.45), (0, 2.95, -2.78), (0, 2.68, -2.92)], [0.20, 0.21, 0.27, 0.30], STONE),
        Tube([(0, 3.9, -1.95), (0, 3.2, -2.05), (0, 2.7, -2.15)], [0.22, 0.40, 0.50], STONE, 0.30),
        both(Ball((0.27, 2.62, -2.52), (0.23, 0.20, 0.32), STONE, 0.12)), melt=0.22)
    return Joined(Carved(Joined(face, lid), line), nose)


def _hair():
    """Combed back from the forehead, and in heavy locks down to the shoulders."""
    cap = Carved(Ball((0, 4.05, 0.42), (2.32, 2.55, 2.42), HAIR), Ball((0, 3.0, -2.25), (1.68, 2.30, 1.70), HAIR, 0.25))
    mass = Joined(Ball((0, 1.9, 0.85), (2.0, 2.9, 1.55), HAIR), Ball((0, 0.0, 0.95), (1.85, 1.2, 1.30), HAIR, 0.6))
    locks = []
    for number, degrees in enumerate((50, 66, 82, 98, 114, 130, 146, 162, 180)):
        for side in ((-1, 1) if degrees < 180 else (1,)):
            angle = np.radians(degrees) * side
            out = np.array([np.sin(angle), 0, -np.cos(angle)])
            sway = np.array([np.cos(angle), 0, np.sin(angle)]) * 0.28 * (-1) ** number
            low = -0.9 + 0.25 * (number % 3) + (0.5 if degrees < 60 else 0)
            path = [out * 1.25 + (0, 6.1, 0.35), out * 2.22 + (0, 4.9, 0.32), out * 2.42 + sway + (0, 3.4, 0.35), out * 2.25 - sway + (0, 1.8, 0.45), out * 2.20 + sway + (0, low, 0.45)]
            locks.append(Tube(path, [0.24, 0.42, 0.50, 0.46, 0.12], HAIR, 0.10, flat=0.75, up=out))
    top = []
    for number in range(-3, 4):
        across = number * 0.52
        high = 6.35 - 0.075 * number ** 2
        top.append(Tube([(across * 0.9, high - 0.95, -1.62), (across, high - 0.12, -0.75), (across * 0.95, high + 0.08, 0.5), (across * 0.7, high - 0.6, 1.9)], [0.20, 0.36, 0.38, 0.25], HAIR, 0.10))
    return Joined(cap, mass, *locks, *top, melt=0.12)


def _beard():
    """One mass, parted into locks that come together at its tip."""
    mass = Joined(Ball((0, 0.75, -1.45), (1.32, 1.25, 0.95), HAIR), Ball((0, -0.35, -1.62), (0.85, 1.15, 0.68), HAIR, 0.5))
    locks = []
    for number in range(-4, 5):
        begins = np.radians(number * 23.0)
        x, z = np.sin(begins), -np.cos(begins)
        wave = 0.13 * (-1) ** number
        end = -1.75 + 0.20 * abs(number)
        locks.append(Tube([(1.42 * x, 1.75 - 0.05 * abs(number), -0.55 + 1.45 * z), (1.40 * x + wave, 0.75, -0.75 + 1.50 * z), (0.92 * x - wave, -0.35, -1.05 + 1.18 * z), (0.42 * x + wave, end, -1.62 + 0.45 * z)],
            [0.20, 0.33, 0.30, 0.08], HAIR, 0.07))
    moustache = both(Tube([(0.04, 2.30, -2.52), (0.48, 2.18, -2.50), (0.98, 1.78, -2.15), (1.32, 1.22, -1.72)], [0.17, 0.27, 0.23, 0.07], HAIR, 0.05))
    moustache.melt = 0.08
    lip = Ball((0, 1.72, -2.20), (0.42, 0.13, 0.20), STONE, 0.05)
    return Joined(mass, *locks, moustache, lip, melt=0.10)


_BAND = Loft([[4.88, 2.66, 2.84, 0.30], [5.10, 2.66, 2.84, 0.30], [5.34, 2.60, 2.78, 0.30]], BAND, 0.05, edge=0.06)
STATUE = Statue(Broken(Joined(_face(), _hair(), _beard(), _BAND), (0, -0.75, 0.4), (0.1, -1, 0.15), 0.35), cell=0.075, triangles=9000, reach=0.45)
