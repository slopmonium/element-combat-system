"""A great beast that lies curled around a sleeping child. Seen from +Z one sees the child, and the beast's
back is toward -Z. Tone 1 is the child, tone 2 its cloth, tone 3 the dark of eyes and nose."""
import numpy as np

from statue_plan import Statue
from volumes import Ball, Band, Beyond, Carved, Joined, Tube, both

BEAST, CHILD, CLOTH, DARK = 0, 1, 2, 3


def _round(degrees, out, high):
    angle = np.radians(degrees)
    return np.array([np.sin(angle) * out * 1.18, high, np.cos(angle) * out])


def _body():
    """From the haunches on the left, round the back, to the neck on the right."""
    trunk = Tube([_round(-75, 1.30, 0.62), _round(-112, 1.42, 0.86), _round(-150, 1.45, 0.92), _round(172, 1.42, 0.92), _round(135, 1.42, 1.00), _round(100, 1.42, 1.06), _round(72, 1.50, 0.96)], [0.55, 0.84, 0.82, 0.84, 0.92, 0.80, 0.58], BEAST, 0.3)
    haunch = Ball(_round(-96, 1.42, 0.78), (0.86, 0.80, 0.90), BEAST, 0.35)
    shoulder = Ball(_round(112, 1.50, 0.98), (0.80, 0.86, 0.80), BEAST, 0.35)
    spine = Tube([_round(-100, 1.62, 1.55), _round(-150, 1.72, 1.66), _round(170, 1.72, 1.68), _round(128, 1.72, 1.80), _round(92, 1.66, 1.68)], [0.10, 0.17, 0.17, 0.20, 0.13], BEAST, 0.4)
    ribs = [Tube([_round(at, 1.98, 1.35), _round(at + 4, 2.24, 0.85), _round(at + 9, 2.10, 0.32)], [0.05, 0.10, 0.05], BEAST, 0.24) for at in (-168, -178, 172, 162, 152)]
    return [trunk, haunch, shoulder, spine, *ribs]


def _legs():
    hind = Tube([_round(-88, 1.55, 0.66), _round(-62, 1.72, 0.52), _round(-48, 1.50, 0.26), _round(-30, 1.62, 0.20)], [0.52, 0.42, 0.24, 0.20], BEAST, 0.28)
    hind_paw = Tube([_round(-32, 1.62, 0.18), _round(-14, 1.78, 0.16)], [0.22, 0.25], BEAST, 0.12, flat=0.75)
    front = Tube([_round(104, 1.62, 0.70), _round(78, 2.02, 0.40), _round(48, 1.98, 0.24), _round(24, 1.98, 0.20)], [0.44, 0.34, 0.25, 0.22], BEAST, 0.25)
    paw = Tube([_round(26, 1.98, 0.18), _round(9, 2.02, 0.16)], [0.24, 0.28], BEAST, 0.12, flat=0.75)
    toes = []
    for degrees, out in ((3.0, 2.02), (-20, 1.80)):
        middle, ahead = _round(degrees + 4, out, 0.17), _round(degrees - 6, out, 0.0) - _round(degrees + 6, out, 0.0)
        ahead /= np.linalg.norm(ahead)
        aside = np.array([-ahead[2], 0, ahead[0]])
        toes += [Tube([middle + aside * step - ahead * 0.12, middle + aside * step + ahead * (0.20 - abs(step) * 0.4)], [0.085, 0.095], BEAST, 0.03) for step in (-0.17, -0.055, 0.06, 0.175)]
    return [hind, hind_paw, front, paw, *toes]


def _head():
    """Lies on the front leg, the snout toward the child's feet."""
    root, brow = _round(64, 1.56, 0.86), _round(44, 1.56, 0.80)
    ahead = np.array([-0.88, -0.22, 0.42])
    ahead /= np.linalg.norm(ahead)
    aside = np.cross(ahead, [0, 1, 0])
    aside /= np.linalg.norm(aside)
    up = np.cross(aside, ahead)
    at = lambda x, y, z: brow + aside * x + up * y + ahead * z
    skull = Ball(brow, (0.47, 0.42, 0.50), BEAST, 0.3, np.stack([aside, up, ahead]))
    neck = Tube([_round(84, 1.48, 1.02), root, brow - ahead * 0.1], [0.66, 0.56, 0.42], BEAST, 0.3)
    snout = Tube([at(0, -0.04, 0.25), at(0, -0.09, 0.62), at(0, -0.13, 0.92)], [0.30, 0.225, 0.185], BEAST, 0.16, flat=0.86, up=up)
    jaw = Tube([at(0, -0.26, 0.05), at(0, -0.29, 0.52), at(0, -0.27, 0.80)], [0.22, 0.155, 0.11], BEAST, 0.08)
    nose = Ball(at(0, -0.06, 1.07), (0.10, 0.075, 0.07), DARK, 0.05, np.stack([aside, up, ahead]))
    parts = [neck, skull, snout, jaw, nose]
    for side in (-1, 1):
        parts.append(Tube([at(side * 0.10, 0.22, 0.42), at(side * 0.25, 0.24, 0.22), at(side * 0.36, 0.14, 0.02)], [0.05, 0.095, 0.05], BEAST, 0.12))
        parts.append(Tube([at(side * 0.13, 0.115, 0.475), at(side * 0.215, 0.10, 0.39), at(side * 0.30, 0.115, 0.27)], [0.018, 0.034, 0.018], DARK, 0.015))
        parts.append(Tube([at(side * 0.27, 0.28, -0.12), at(side * 0.36, 0.52, -0.24), at(side * 0.40, 0.68, -0.38)], [0.17, 0.12, 0.03], BEAST, 0.10, flat=0.45, up=ahead))
    return parts


def _tail():
    return Tube([_round(-84, 2.10, 0.55), _round(-60, 2.42, 0.32), _round(-34, 2.42, 0.26), _round(-10, 2.36, 0.24), _round(8, 2.42, 0.20)], [0.24, 0.24, 0.29, 0.27, 0.07], BEAST, 0.14)


def _child():
    """On its side, facing whoever comes, the head on the haunch and the knees drawn up."""
    size, place = 1.42, np.array([0.02, -0.31, -0.02])
    at = lambda x, y, z: place + size * np.array([x, y, z])
    tube = lambda line, widths, tone, melt, **how: Tube([at(*point) for point in line], [size * wide for wide in widths], tone, melt, **how)
    head = np.array([-0.60, 0.66, 0.13])
    seen = lambda x, y, z: at(*(head + [x, y, z]))
    shirt = tube([(-0.36, 0.55, 0.05), (-0.16, 0.50, 0.03), (0.08, 0.44, 0.05), (0.30, 0.40, 0.16)], [0.15, 0.20, 0.215, 0.225], CLOTH, 0.10)
    hem = tube([(0.20, 0.42, 0.34), (0.40, 0.44, 0.30), (0.44, 0.30, 0.06)], [0.06, 0.07, 0.05], CLOTH, 0.12)
    neck = tube([(-0.34, 0.56, 0.06), (-0.52, 0.63, 0.10)], [0.10, 0.09], CHILD, 0.06)
    skull = Ball(seen(0, 0, 0), np.array([0.185, 0.19, 0.19]) * size, CHILD, 0.05)
    cheek = Ball(seen(0.06, -0.07, 0.09), np.array([0.125, 0.11, 0.11]) * size, CHILD, 0.10)
    nose = Ball(seen(0.05, -0.035, 0.205), 0.026 * size, CHILD, 0.04)
    lids = [Tube([seen(x - 0.03, y + 0.004, z), seen(x, y - 0.012, z + 0.008), seen(x + 0.03, y + 0.002, z - 0.006)], [0.008, 0.013, 0.008], DARK, 0.01) for x, y, z in ((-0.015, 0.005, 0.187), (0.118, -0.025, 0.158))]
    # Hair falls over the brow and down behind.
    hair = Ball(seen(-0.045, 0.055, -0.035), np.array([0.19, 0.185, 0.20]) * size, CLOTH, 0.03)
    locks = [Tube([seen(*point) for point in line], [0.07, 0.085, 0.02], CLOTH, 0.05) for line in (((-0.02, 0.19, 0.06), (0.05, 0.14, 0.15), (0.11, 0.05, 0.17)), ((-0.08, 0.17, 0.08), (-0.08, 0.10, 0.17), (-0.09, 0.0, 0.175)), ((-0.16, 0.08, 0.05), (-0.18, -0.03, 0.10), (-0.13, -0.13, 0.11)))]
    sleeve = tube([(-0.26, 0.56, 0.16), (-0.16, 0.46, 0.33)], [0.10, 0.095], CLOTH, 0.06)
    arm = tube([(-0.18, 0.48, 0.30), (-0.13, 0.43, 0.37), (-0.36, 0.49, 0.42)], [0.065, 0.062, 0.05], CHILD, 0.04)
    hand = Ball(at(-0.42, 0.51, 0.40), np.array([0.07, 0.045, 0.055]) * size, CHILD, 0.04)
    legs = []
    for ahead, lift in ((0.07, 0.09), (-0.03, -0.09)):
        knee, foot = (0.36, 0.33 + lift, 0.56 + ahead), (0.68, 0.22 + lift * 0.6, 0.36 + ahead)
        legs += [tube([(0.24, 0.40 + lift * 0.5, 0.20), knee], [0.13, 0.095], CHILD, 0.06), tube([knee, foot], [0.09, 0.06], CHILD, 0.05), tube([foot, (0.77, foot[1] + 0.01, foot[2] + 0.13)], [0.06, 0.045], CHILD, 0.04, flat=0.8)]
    return [shirt, hem, neck, skull, cheek, nose, *lids, hair, *locks, sleeve, arm, hand, *legs]


def _bed():
    return Band((0, -0.32, 0.1), (0, 1, 0), 0.42, 3.05, 2.75, up=(0, 0, 1), tone=BEAST, melt=0.10, edge=0.16)


STATUE = Statue(Carved(Joined(_bed(), *_body(), *_legs(), _tail(), *_head(), *_child()), Beyond((0, -0.72, 0), (0, -1, 0), 0.02)), cell=0.043, triangles=12000, reach=0.28)
