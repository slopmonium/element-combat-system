"""Legs, their armour and the shoes."""
import numpy as np

from form import Form, Profile, around, bump, curve, sweep
from patch import Pattern, wrap
from piece import Piece, pair
from skin import ANKLE_CLOTH, LEG, SHIN_PLATE, SHOE, THIGH_PLATE


def trousers(bulk):
    """Slim at the top, where they are under the skirt and would poke through."""
    b = bulk
    rows = Profile([
        (0.04, 0.052 * b, 0.056 * b), (-0.06, 0.066 * b, 0.071 * b), (-0.18, 0.068 * b, 0.075 * b, -0.003), (-0.33, 0.056 * b, 0.063 * b, -0.004),
        (-0.43, 0.047 * b, 0.053 * b, -0.004), (-0.50, 0.047 * b, 0.053 * b, 0.004), (-0.60, 0.050 * b, 0.060 * b, 0.013), (-0.74, 0.038 * b, 0.044 * b, 0.008), (-0.84, 0.031 * b, 0.036 * b),
    ])

    def surface(degrees, height):
        width, depth, back = rows(height)
        folds = 0.0028 * np.sin(height * 150 + np.radians(degrees) * 1.0) * bump(height, -0.46, 0.09)
        return around(degrees, width + folds, depth + folds, height, back)
    form = wrap(Pattern(np.linspace(-180, 180, 15), np.linspace(-0.84, 0.04, 17), "under"), surface)
    return pair(Piece(form, "leg_r", LEG))


def leg_plates(bulk):
    """Plates on the thigh, a knee cup with a wing, and greaves that show the calf."""
    b = bulk
    thigh, shin = Form(), Form()

    def cuisse(degrees, along):
        height = np.interp(along, [0, 1], [-0.225, -0.385]) - 0.018 * bump(degrees, 0, 50) * (1 - 2 * along)
        width = np.interp(along, [0, 1], [0.076, 0.062]) * b
        return around(degrees, width, width * 1.08 + 0.006 * bump(degrees, 0, 14), height, -0.003)
    thigh.merge(wrap(Pattern(np.linspace(-104, 104, 13), np.array([0, 0.09, 0.11, 0.4, 0.7, 1.0]), lambda _u, v: "trim" if v < 0.10 else "metal"),
                     cuisse, 0.004, lift=lambda _u, v: np.where(v < 0.10, 0.0022, 0.0), back=False))

    def knee(degrees, along):
        bulge = np.sin(np.pi * np.clip(along, 0.0, 1.0)) ** 0.75
        point = bump(degrees, 0, 26)
        reach = 0.052 * b + (0.012 + 0.010 * point) * bulge
        return around(degrees, reach, reach * 1.08, 0.068 - 0.128 * along, -0.004)
    shin.merge(wrap(Pattern(np.linspace(-122, 122, 17), np.array([0, 0.11, 0.3, 0.5, 0.7, 0.89, 1.0]), lambda _u, v: "trim" if v < 0.11 or v > 0.89 else "metal"),
                    knee, 0.004, back=False))

    def wing(across, along):
        angle = np.pi * (0.10 + 0.80 * across)
        reach = 0.020 + along * (0.038 + 0.009 * np.sin(across * np.pi * 5) ** 2)
        return np.stack([0.062 * b + 0.008 * along, 0.004 + np.cos(angle) * reach, -0.010 + np.sin(angle) * reach], axis=-1)
    shin.merge(wrap(Pattern(np.linspace(0, 1, 11), np.array([0, 0.5, 0.8, 1.0]), lambda _u, v: "trim" if v > 0.8 else "metal"), wing, 0.005))

    rows = Profile([(-0.045, 0.053 * b, 0.060 * b, 0.002), (-0.12, 0.057 * b, 0.069 * b, 0.013), (-0.18, 0.055 * b, 0.066 * b, 0.013), (-0.28, 0.043 * b, 0.050 * b, 0.005), (-0.36, 0.039 * b, 0.046 * b, -0.002), (-0.40, 0.043 * b, 0.053 * b, -0.006)])

    def greave(degrees, height):
        width, depth, back = rows(height)
        return around(degrees, width, depth + 0.008 * bump(degrees, 0, 12) * np.interp(height, [-0.38, -0.30, -0.08], [0, 1, 0.6]), height, back)
    vs = np.array([-0.045, -0.057, -0.060, -0.10, -0.15, -0.20, -0.26, -0.32, -0.366, -0.369, -0.385, -0.400])
    stuff = lambda _u, v: "trim" if v > -0.058 or -0.385 < v < -0.368 else "metal"
    shin.merge(wrap(Pattern(np.linspace(-180, 180, 19), vs, stuff), greave, lift=lambda _u, v: np.where((v > -0.058) | ((v < -0.368) & (v > -0.386)), 0.0025, 0.0)))
    return pair(Piece(thigh, "leg_r", THIGH_PLATE, "plate"), Piece(shin, "shin_r", SHIN_PLATE, "plate"))


def sabatons(bulk):
    """Shoes of plates that overlap toward the toes, on a dark sole with a heel."""
    b = bulk
    ground = -0.47
    # Along the foot: half-width, how high its back rises, and how far out it lies.
    foot = Profile([(-0.068, 0.004, 0.022, 0.0), (-0.066, 0.016, 0.050, 0.0), (-0.060, 0.026, 0.074, 0.0), (-0.045, 0.036, 0.092, 0.0), (-0.015, 0.041, 0.100, 0.0), (0.030, 0.042, 0.084, 0.0), (0.075, 0.046, 0.062, 0.002), (0.110, 0.045, 0.047, 0.003), (0.140, 0.034, 0.035, 0.002), (0.158, 0.010, 0.022, 0.0)])

    def upper(across, along):
        """[across] goes over the foot from one side of the sole to the other."""
        width, tall, side = foot(along)
        # Each plate starts a little above the end of the one behind it.
        plates = np.interp(along, [0.018, 0.0181, 0.048, 0.0481, 0.078, 0.0781, 0.108, 0.1081, 0.16], [0, 0.005, 0.001, 0.005, 0.001, 0.005, 0.001, 0.004, 0])
        angle = np.pi * across
        x = side - np.cos(angle) * (width * b + plates)
        y = ground + 0.018 + np.sin(angle) ** 0.75 * (tall - 0.018 + plates)
        ridge = 0.004 * bump(across, 0.5, 0.08)
        return np.stack([x, y + ridge, -along], axis=-1)
    alongs = np.array([-0.068, -0.066, -0.060, -0.045, -0.015, 0.018, 0.0181, 0.034, 0.048, 0.0481, 0.064, 0.078, 0.0781, 0.094, 0.108, 0.1081, 0.128, 0.146, 0.158])
    stuff = lambda _u, v: "trim" if v > 0.146 or 0.0181 < v < 0.034 else "metal"
    plates = wrap(Pattern(np.linspace(0, 1, 10), alongs, stuff), upper)

    sole = Form()
    stations = np.array([-0.064, -0.050, -0.012, 0.030, 0.075, 0.112, 0.144, 0.162])
    width, _, side = foot(np.clip(stations, -0.058, 0.158))
    heel = np.array([1, 1, 1, 0, 0, 0, 0, 0])
    for low, high, chosen in ((ground + 0.004, ground + 0.021, slice(None)), (ground, ground + 0.012, slice(0, 3))):
        at, wide, out = stations[chosen], width[chosen] * b + 0.004, side[chosen]
        ring = [(o - w, -a) for w, a, o in zip(wide, at, out)] + [(o + w, -a) for w, a, o in reversed(list(zip(wide, at, out)))]
        n = len(ring)
        points = [(x, y, z) for y in (low, high) for x, z in ring]
        faces = [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)] + [tuple(range(n))[::-1], tuple(range(n, 2 * n))]
        sole.merge(Form().add(points, faces, "sole").outward())
    ankle = Profile([(-0.34, 0.036 * b, 0.043 * b, -0.002), (-0.39, 0.036 * b, 0.046 * b, -0.004), (-0.43, 0.034 * b, 0.048, -0.006)])

    def joint(degrees, height):
        w, d, back = ankle(height)
        return around(degrees, w, d, height, back)
    under = wrap(Pattern(np.linspace(-180, 180, 13), np.linspace(-0.43, -0.34, 4), "leather"), joint)
    return pair(Piece(plates, "shin_r", SHOE, "plate"), Piece(sole, "shin_r", SHOE, "plate"), Piece(under, "shin_r", ANKLE_CLOTH))
