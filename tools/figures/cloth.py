"""Cloth and plates that hang from the belt and the shoulders, and swing."""
import numpy as np

from form import Form, Profile, around, ball, bump, curve, sweep
from patch import Pattern, lines, wrap
from measures import Sheet
from piece import Piece
from skin import SPINE, TORSO, hanging

## The crown of src/visuals/emblem/emblem_glyph.gd, y up.
CROWN = [
    [(-0.72, -0.42), (-0.92, 0.42), (-0.44, 0.02), (0.0, 0.78), (0.44, 0.02), (0.92, 0.42), (0.72, -0.42)],
    [(-0.72, -0.54), (0.72, -0.54), (0.72, -0.78), (-0.72, -0.78)],
]


def sheets(bulk):
    """The joints that swing a cape, a skirt open in front, and two ribbons in the hair."""
    b = bulk

    def raised(rows, by):
        return [(height + by, width, depth, back) for height, width, depth, back in rows]
    return {
        "cape": Sheet("cape", "torso", [112.0, 146.0, 180.0, 214.0, 248.0], raised([
            (0.36, 0.170 * b, 0.120 * b, 0.014), (0.12, 0.196 * b, 0.146 * b, 0.022), (-0.12, 0.222 * b, 0.190 * b, 0.034),
            (-0.36, 0.250 * b, 0.222 * b, 0.048), (-0.60, 0.270 * b, 0.240 * b, 0.060)], 0.97)),
        "skirt": Sheet("skirt", "hips", [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0], raised([
            (0.03, 0.130 * b, 0.108 * b, 0.0), (-0.20, 0.180 * b, 0.160 * b, 0.0), (-0.44, 0.215 * b, 0.200 * b, 0.0), (-0.66, 0.240 * b, 0.230 * b, 0.0)], 0.92), True),
        "hair": Sheet("hair", "head", [160.0, 200.0], raised([(0.22, 0.05, 0.03, 0.12), (0.10, 0.08, 0.03, 0.15), (-0.02, 0.08, 0.03, 0.15), (-0.12, 0.08, 0.03, 0.14)], 1.44)),
    }


def pleats(degrees, count, seed=0.0):
    """Folds with round backs and narrow valleys, no two alike."""
    phase = np.radians(degrees) * count + seed + 0.55 * np.sin(np.radians(degrees) * 3 + seed)
    return (1 - 2 * np.abs(np.sin(phase / 2)) ** 1.4) * -1


def emblem(pattern, middle, size, stuff):
    """The crown, [size] being half its width in the pattern's own measures."""
    for polygon in CROWN:
        pattern.mark([(middle[0] + x * size[0], middle[1] + y * size[1]) for x, y in polygon], stuff)
    return pattern


def cape(bulk, sheet):
    b = bulk
    rows = Profile([(0.455, 0.090 * b, 0.074 * b, 0.010), (0.42, 0.150 * b, 0.104 * b, 0.012), (0.32, 0.178 * b, 0.130 * b, 0.014), (0.12, 0.196 * b, 0.148 * b, 0.022),
                    (-0.12, 0.222 * b, 0.190 * b, 0.034), (-0.36, 0.250 * b, 0.222 * b, 0.048), (-0.62, 0.272 * b, 0.242 * b, 0.060)])
    top, hem = 0.455, -0.60

    def surface(degrees, height):
        width, depth, back = rows(height)
        hang = np.clip((top - height) / (top - hem), 0, 1)
        fold = 1 + pleats(degrees, 9, 0.6) * (0.016 + 0.105 * hang**1.1)
        # Longest in the middle.
        lower = height - 0.045 * hang**3 * np.cos(np.radians(degrees - 180)) ** 2 + 0.03 * hang**3
        return around(degrees, width * fold, depth * fold, lower, back)

    def stuff(degrees, height):
        side = min(degrees - 98, 262 - degrees)
        if height < hem + 0.030 or side < 4:
            return "trim"
        return "cloth" if hem + 0.040 < height < hem + 0.085 else "tint"
    us = lines(98, 262, 34, 102, 258)
    vs = lines(hem, top, 13, hem + 0.030, hem + 0.040, hem + 0.085)
    pattern = emblem(Pattern(us, vs, stuff), (180, -0.035), (25, 0.105), "trim")
    form = wrap(pattern, surface, 0.007, "lining")
    # A rolled collar from one clasp around the neck to the other.
    roll = Form()
    path = curve([(0.112 * b, 0.418, -0.050), (0.140 * b, 0.436, 0.000), (0.108 * b, 0.468, 0.062), (0.0, 0.486, 0.090), (-0.108 * b, 0.468, 0.062), (-0.140 * b, 0.436, 0.000), (-0.112 * b, 0.418, -0.050)], 19)
    widths = np.interp(np.linspace(0, 1, 19), [0, 0.12, 0.5, 0.88, 1], [0.012, 0.019, 0.025, 0.019, 0.012]) * (1 + 0.10 * np.sin(np.arange(19) * 2.1))
    roll.merge(sweep(path, widths, "tint", lambda p: (p[0], 0.05, p[2]), 0.85, shade=0.94))
    clasps = Form()
    for side in (-1, 1):
        at = np.array([0.112 * b * side, 0.416, -0.056])
        clasps.merge(ball(0.021, "trim", at, (1, 1, 0.5), 10, 4), ball(0.012, "glow", at + (0, 0, -0.007), (1, 1, 0.6), 8, 4, 0.85))
    chain = curve([(0.108 * b, 0.408, -0.066), (0.058 * b, 0.386, -0.108), (0.0, 0.378, -0.128), (-0.058 * b, 0.386, -0.108), (-0.108 * b, 0.408, -0.066)], 21)
    clasps.merge(sweep(chain, np.where(np.arange(21) % 2 == 0, 0.0062, 0.0034), "trim", (0, 0, -1), 0.8, [(1, 0), (0, 1), (-1, 0), (0, -1)]))
    return [Piece(form, "torso", hanging(sheet)), Piece(roll, "torso", TORSO), Piece(clasps, "torso", TORSO)]


def skirt(bulk, sheet):
    """Open in front and long behind."""
    b = bulk
    low = -0.555
    rows = Profile([(0.09, 0.106 * b + 0.010, 0.086 * b + 0.010), (0.0, 0.132 * b, 0.110 * b), (-0.14, 0.162 * b, 0.146 * b), (-0.34, 0.200 * b, 0.190 * b, 0.01), (-0.56, 0.225 * b, 0.225 * b, 0.02)])

    def surface(degrees, height):
        width, depth, back = rows(height)
        fold = 1 + pleats(degrees, 13) * 0.115 * np.clip((0.09 - height) / 0.65, 0, 1)
        return around(degrees, width * fold, depth * fold, height, back)

    def stuff(_u, v):
        return "trim" if low + 0.012 < v < low + 0.030 else "cloth"
    pattern = Pattern(np.linspace(58, 302, 45), lines(low, 0.09, 9, low + 0.012, low + 0.030), stuff)
    return [Piece(wrap(pattern, surface, 0.006, "lining"), "hips", hanging(sheet))]


def tassets(bulk, sheet):
    """Three plates over each hip."""
    b = bulk
    form = Form()
    rows = Profile([(0.06, 0.124 * b + 0.014, 0.100 * b + 0.018), (-0.02, 0.150 * b + 0.010, 0.128 * b + 0.010), (-0.14, 0.178 * b, 0.158 * b), (-0.24, 0.200 * b, 0.180 * b)])
    for low, high, half, out in ((-0.178, -0.085, 30, 0.0), (-0.105, -0.015, 34, 0.007), (-0.035, 0.055, 37, 0.014)):
        def surface(across, along):
            height = high + (low - high) * along - 0.026 * np.cos(across * np.pi / 2) * along
            width, depth = rows(height)
            swell = out + 0.006 * bump(across, 0, 0.14)
            return around(90 + across * half * (1 + 0.10 * along), width + swell, depth + swell, height)
        form.merge(wrap(Pattern(lines(-1, 1, 9, -0.90, 0.90), np.array([0, 0.45, 0.83, 0.86, 1.0]), lambda u, v: "trim" if v > 0.85 or abs(u) > 0.90 else "metal"),
                        surface, 0.005, lift=lambda _u, v: np.where(v > 0.85, 0.0022, 0.0), back=False))
    return [Piece(form, "hips", hanging(sheet), "plate"), Piece(form.mirrored(), "hips", hanging(sheet), "plate")]


def tabard(bulk, sheet):
    """A long panel in front with a pointed end and the crown on it."""
    b = bulk
    rows = Profile([(0.075, 0.12 * b, 0.092 * b + 0.024), (-0.06, 0.15 * b, 0.130 * b), (-0.24, 0.17 * b, 0.152 * b), (-0.50, 0.185 * b, 0.170 * b)])

    def surface(across, along):
        height = 0.075 - along * (0.455 + 0.075 * (1 - np.abs(across)))
        width, depth = rows(height)
        wave = 0.006 * np.sin(across * 5.0 + 0.6) * along
        return around(across * (21 + 3 * along), width + wave, depth + wave, height)

    def stuff(across, along):
        return "trim" if abs(across) > 0.86 or along > 0.955 else "tint"
    pattern = Pattern(lines(-1, 1, 9, -0.86, 0.86), lines(0, 1, 10, 0.955), stuff)
    emblem(pattern, (0, 0.60), (0.56, -0.090), "trim")
    return [Piece(wrap(pattern, surface, 0.006, "lining"), "hips", hanging(sheet))]


def belt(bulk):
    b = bulk
    form, metal = Form(), Form()
    rows = Profile([(0.052, 0.116 * b + 0.018, 0.094 * b + 0.020), (0.085, 0.112 * b + 0.019, 0.090 * b + 0.021), (0.118, 0.106 * b + 0.018, 0.086 * b + 0.020)])

    def surface(degrees, height):
        return around(degrees, *rows(height)[:2], height)
    form.merge(wrap(Pattern(np.linspace(-180, 180, 25), np.array([0.054, 0.062, 0.108, 0.116]), lambda _u, v: "trim" if v < 0.062 or v > 0.108 else "leather"), surface, 0.004, back=False))
    front = np.array([0, 0.085, -0.090 * b - 0.024])
    metal.merge(ball(0.040, "trim", front, (1.0, 1.0, 0.32), 6, 4), ball(0.025, "glow", front + (0, 0, -0.008), (1.0, 1.0, 0.40), 6, 4, 0.8))
    for degrees in (-62, -38, 38, 62, 118, 150, 180, 210, 242):
        metal.merge(ball(0.0085, "trim", surface(np.array([degrees]), np.array([0.085]))[0], (1, 1, 1), 6, 4))
    return [Piece(form, "hips", SPINE), Piece(metal, "hips", SPINE)]


def shirt(outline):
    """Cloth under the armour, from the hips to the chest. In the torso's own heights."""
    def surface(degrees, height):
        width, depth, back = outline(height)
        folds = 0.0025 * np.sin(np.radians(degrees) * 9) * bump(height, 0.10, 0.06)
        return around(degrees, width + 0.008 + folds, depth + 0.008 + folds, height, back)
    return [Piece(wrap(Pattern(np.linspace(-180, 180, 21), np.linspace(-0.04, 0.24, 6), "cloth"), surface), "torso", SPINE)]
