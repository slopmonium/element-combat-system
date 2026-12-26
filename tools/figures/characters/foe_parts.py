"""Parts for enemies, of whom many are seen at once and mostly from afar: a few large faces each, and
shapes that can be told apart by their outline. A whole enemy has at most LIMIT triangles.

Lengths are for a bulk of 1 and grow with it, apart from what sits on the head or in the hands."""
import numpy as np

from kit.body.skin import ANKLE_CLOTH, FORE, HAND, HEAD, ITEM, LEG, NECK, PAULDRON, SHIN_PLATE, SHOE, SLEEVE, SPINE, TORSO, hanging, smooth
from kit.body.standard import HIP_HEIGHT, Sheet
from kit.shapes.form import Form, around, sweep
from kit.shapes.patch import Pattern, wrap
from kit.shapes.piece import Piece, pair

LIMIT = 1500
## Turn a shape that is built upward: to point out of the hand, and to lie across that.
AHEAD = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
ACROSS = np.array([[0, 1, 0], [-1, 0, 0], [0, 0, 1]])
SQUARE = [(np.cos(a), np.sin(a)) for a in np.linspace(0, 2 * np.pi, 5)[:-1]]
FIVE = [(np.cos(a), np.sin(a)) for a in np.linspace(0, 2 * np.pi, 6)[:-1]]


def tube(rows, stuff, columns=6, caps=(False, False), start=0.0):
    """Rings from below to above or the other way: height, half-width, half-depth and how far back.
    [stuff] is a name, or one for each band. [caps] close the first and the last ring."""
    degrees = start + np.arange(columns) * 360.0 / columns
    points = np.concatenate([around(degrees, row[1], row[2], row[0], row[3] if len(row) > 3 else 0.0) for row in rows])
    bands = len(rows) - 1
    names = [stuff] * bands if isinstance(stuff, str) else list(stuff)
    faces, kinds = [], []
    for band in range(bands):
        for i in range(columns):
            j = (i + 1) % columns
            faces.append((band * columns + i, band * columns + j, (band + 1) * columns + j, (band + 1) * columns + i))
            kinds.append(names[band])
    if caps[0]:
        faces.append(tuple(range(columns))[::-1])
        kinds.append(names[0])
    if caps[1]:
        faces.append(tuple(range(bands * columns, (bands + 1) * columns)))
        kinds.append(names[-1])
    return Form().add(points, faces, kinds).outward()


def lined(form, stuff="inner", gap=0.006, below=np.inf, down=0.0):
    """The same with an inside, for cloth that one can look under. Faces that reach above [below] get none.
    What comes to lie flat when an arm is raised needs its inside further [down]."""
    middle = form.points * (1, 0, 1)
    inner = form.points - middle / np.maximum(np.linalg.norm(middle, axis=1, keepdims=True), 1e-6) * gap - (0, down, 0)
    # Both sides are cut into the same triangles, or they cross where a face is bent.
    cut = [(face[0], one, two) for face in form.faces for one, two in zip(face[1:-1], face[2:])]
    kinds = [stuff_ for face, stuff_ in zip(form.faces, form.stuff) for _ in face[2:]]
    seen = [face for face in cut if form.points[list(face), 1].max() < below]
    used = sorted({corner for face in seen for corner in face})
    place = {corner: index for index, corner in enumerate(used)}
    outside = Form().add(form.points, cut, kinds, form.shade)
    return outside.add(inner[used], [tuple(place[corner] for corner in face[::-1]) for face in seen], stuff, form.shade[used])


def spike(at, way, long, wide, stuff="metal", sides=4):
    """A pyramid without a base, which is inside of something."""
    way = np.asarray(way, float) / np.linalg.norm(way)
    one = np.cross(way, (0.3, 0.9, 0.2) if abs(way[1]) < 0.8 else (1, 0, 0))
    one /= np.linalg.norm(one)
    other, turns = np.cross(way, one), np.linspace(0, 2 * np.pi, sides, endpoint=False)
    at = np.asarray(at, float)
    points = [at + (one * np.cos(a) + other * np.sin(a)) * wide for a in turns] + [at + way * long]
    return Form().add(points, [(i, (i + 1) % sides, sides) for i in range(sides)], stuff)


# The body

def trunk(b, rows, stuff, columns=8):
    return Piece(tube([(h, w * b, d * b, *more) for h, w, d, *more in rows], stuff, columns, start=180.0 / columns), "torso", SPINE)


def arms(b, stuff=("cloth",) * 6, wide=1.0, bands=6):
    """From inside the shoulder to the wrist, or with fewer [bands] to where something covers them."""
    rows = [(0.035, 0.040, 0.045), (-0.05, 0.062, 0.064), (-0.21, 0.054, 0.056), (-0.268, 0.050, 0.054), (-0.30, 0.050, 0.054), (-0.37, 0.056, 0.058), (-0.50, 0.034, 0.036)][:bands + 1]
    return pair(Piece(tube([(h, w * b * wide, d * b * wide) for h, w, d in rows], stuff, 7, start=30), "arm_r", SLEEVE))


def fists(stuff="leather", size=1.0):
    rows = [(0.080, 0.026, 0.028), (0.032, 0.046, 0.048), (-0.022, 0.052, 0.054), (-0.052, 0.034, 0.042)]
    return pair(Piece(tube([(h * size, w * size, d * size) for h, w, d in rows], stuff, 6, (False, True)), "grip_r", HAND))


def legs(b, stuff="under", wide=1.0):
    rows = [(0.02, 0.078, 0.092), (-0.20, 0.076, 0.082), (-0.405, 0.056, 0.060), (-0.47, 0.054, 0.060), (-0.54, 0.056, 0.062)]
    return pair(Piece(tube([(h, w * b * wide, d * b * wide) for h, w, d in rows], stuff, 7, start=30), "leg_r", LEG))


def boots(b, stuff="leather", cuff="trim", wide=1.0, shafts=True):
    """[wide] widens the shafts, and the feet by half as much. Without [shafts] they are only shoes."""
    rows = [(-0.045, 0.084, 0.088), (-0.085, 0.080, 0.084), (-0.24, 0.062, 0.068, 0.004), (-0.385, 0.052, 0.060, 0.004)]
    shaft = tube([(h, w * b * wide, d * b * wide, *back) for h, w, d, *back in rows], (cuff, stuff, stuff), 7, start=30)
    f = b * (1 + wide) / 2
    sections = [(0.075, 0.040, 0.045), (-0.030, 0.050, 0.060), (-0.120, 0.058, 0.012), (-0.205, 0.030, -0.018)] # how far back, half-width, top
    points = [(x * f, y, z * min(f, 1.15)) for z, w, top in sections for x, y in ((-w, -0.05), (w, -0.05), (w * 0.72, top), (-w * 0.72, top))]
    faces = [(s * 4 + i, s * 4 + (i + 1) % 4, s * 4 + 4 + (i + 1) % 4, s * 4 + 4 + i) for s in range(3) for i in range(4)] + [(0, 3, 2, 1), (12, 13, 14, 15)]
    foot = Form().add(points, faces, stuff).outward()
    return pair(*([Piece(shaft, "shin_r", ANKLE_CLOTH)] if shafts else []), Piece(foot, "foot_r", SHOE, "plate"))


def shoulder_caps(rows, stuff, columns=7, finish="cut", tilt=16.0):
    """Domes over the shoulders, from the rim up. They lean outward."""
    a = np.radians(-tilt)
    lean = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])
    return pair(Piece(tube(rows, stuff, columns, (False, True)).moved(turn=lean), "arm_r", PAULDRON, finish))


def bracers(b):
    """Plates on the forearms."""
    form = tube([(-0.075, 0.072 * b, 0.076 * b), (-0.105, 0.076 * b, 0.080 * b), (-0.205, 0.052 * b, 0.056 * b)], ("trim", "metal"), 7)
    return pair(Piece(form, "fore_r", FORE, "cut"))


def greaves(b):
    """Plates on the shins, with a cup for the knee."""
    form = tube([(0.045, 0.040 * b, 0.048 * b, -0.020), (-0.030, 0.082 * b, 0.092 * b, -0.008), (-0.075, 0.078 * b, 0.088 * b), (-0.350, 0.068 * b, 0.076 * b)], ("trim", "trim", "metal"), 7)
    return pair(Piece(form, "shin_r", SHIN_PLATE, "cut"))


# Cloth

def skirt_sheet(b, outline, columns=6):
    """Few joints, all around. An outline is as in kit.body.standard.Sheet, with heights from the hips."""
    return Sheet("skirt", "hips", [360.0 / columns * i for i in range(columns)], [(HIP_HEIGHT + h, w * b, d * b, 0.0) for h, w, d in outline], True)


def skirt(b, sheet, rows, stuff, columns=10, ragged=0.0, inside="inner"):
    """[ragged] lifts every other point of the hem. [stuff] is a name for each band, or a function of the
    degrees and the band, which may give None to leave the skirt open there."""
    form = tube([(h, w * b, d * b) for h, w, d in rows], "cloth", columns, start=180.0 / columns)
    if callable(stuff):
        kinds = [stuff((180.0 / columns + (i % columns + 0.5) * 360.0 / columns) % 360, i // columns) for i in range(len(form.faces))]
    else:
        kinds = [stuff[i // columns] for i in range(len(form.faces))]
    lowest = int(np.argmin([row[0] for row in rows])) * columns
    form.points[lowest:lowest + columns:2, 1] += ragged
    form.faces, form.stuff = zip(*((face, kind) for face, kind in zip(form.faces, kinds) if kind))
    return Piece(lined(form, inside, below=rows[1][0] + 0.001), "hips", hanging(sheet))


def cape_sheet(b, length=1.0, columns=(120.0, 180.0, 240.0)):
    rows = [(0.40, 0.160, 0.160, 0.04), (0.40 - 0.34 * length, 0.215, 0.205, 0.05), (0.40 - 0.68 * length, 0.255, 0.230, 0.06), (0.40 - 1.02 * length, 0.280, 0.250, 0.06)]
    return Sheet("cape", "torso", list(columns), [(HIP_HEIGHT + 0.05 + h, w * b, d * b, back) for h, w, d, back in rows])


def cape(b, sheet, ragged=0.05, folds=6, stuff="accent", border="trim", start=104, end=256, torn=0.0, deep=0.06):
    """Folds are a zigzag around the back, from [start] to [end] in degrees, and the hem has points. It is shorter
    by [torn] at its end, and has a border [deep] metres high."""
    outline = np.array(sheet.outline) - (HIP_HEIGHT + 0.05, 0, 0, 0)
    top, low = outline[0, 0] + 0.05, outline[-1, 0]

    def surface(degrees, height):
        width, depth, back = (np.interp(height, outline[::-1, 0], outline[::-1, i]) for i in (1, 2, 3))
        hang = np.clip((top - height) / (top - low), 0, 1)
        fold = np.where(np.round((degrees - start) / (end - start) * folds) % 2 == 0, 1.0, -1.0)
        return around(degrees, width * (1 + 0.09 * fold * hang), depth * (1 + 0.09 * fold * hang), height - (ragged * fold - torn * (degrees - start) / (end - start)) * hang ** 6, back)
    pattern = Pattern(np.linspace(start, end, folds + 1), np.array([low, low + deep, low + (top - low) * 0.36, low + (top - low) * 0.70, top]), lambda _u, v: border if v < low + deep else stuff)
    return Piece(wrap(pattern, surface, 0.020, "lining"), "torso", hanging(sheet))


def _over_shoulders(points):
    """Goes along with the arms at the sides, and further down the more so."""
    share = smooth(0.09, 0.19, np.abs(points[:, 0])) * 0.85
    lower, right = smooth(1.38, 1.24, points[:, 1]), points[:, 0] > 0
    result = {"torso": 1 - share}
    for side, here in (("r", right), ("l", ~right)):
        result |= {f"pauldron_{side}": share * here * (1 - lower), f"arm_{side}": share * here * lower}
    return result


def mantle(b, rows, stuff, columns=10, ragged=0.0):
    form = tube([(h, w * b, d * b, *back) for h, w, d, *back in rows], stuff, columns, start=180.0 / columns)
    lowest = int(np.argmin([row[0] for row in rows])) * columns
    form.points[lowest:lowest + columns:2, 1] += ragged
    return Piece(lined(form, gap=0.010, below=rows[1][0] + 0.001, down=0.020), "torso", _over_shoulders)


def strap(b, start, end, stuff="accent", wide=0.032):
    """Across the chest, between places on it: degrees from the front and height."""
    steps = np.linspace(0, 1, 5)
    degrees, heights = (start[i] + (end[i] - start[i]) * steps for i in (0, 1))
    width = np.interp(heights, [0.07, 0.21, 0.34, 0.43], [0.124, 0.138, 0.168, 0.130]) * b + 0.012
    depth = np.interp(heights, [0.07, 0.21, 0.34, 0.43], [0.104, 0.114, 0.124, 0.094]) * b + 0.012
    points = np.concatenate([around(degrees, width, depth, heights + side * wide) for side in (-1, 1)])
    faces = [(i, i + 1, i + 6, i + 5) for i in range(4)]
    form = Form().add(points, faces, stuff)
    form.faces = [face if np.cross(points[face[1]] - points[face[0]], points[face[2]] - points[face[0]])[2] < 0 else face[::-1] for face in faces]
    return Piece(form, "torso", SPINE)


def belt(b, wide, deep, stuff="leather", low=0.055, high=0.125):
    form = tube([(low, wide * b, deep * b), (high, wide * b * 0.96, deep * b * 0.96)], stuff, 10, start=18)
    at, r = np.array([0, (low + high) / 2, -deep * b * 0.93]), (high - low) * 0.72
    buckle = Form().add(at + [(-r, 0, 0), (0, -r, 0), (r, 0, 0), (0, r, 0), (0, 0, -r * 0.55)], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], "trim")
    for face in range(4): # toward the front
        a, one, two = (buckle.points[i] for i in buckle.faces[face])
        if np.cross(one - a, two - a)[2] > 0:
            buckle.faces[face] = buckle.faces[face][::-1]
    return [Piece(form, "hips", SPINE), Piece(buckle, "hips", SPINE, "cut")]


# The head. Heights are above its origin, which is at the jaw.

def skull(stuff="inner", size=1.0):
    """What is seen between hood and mask."""
    return Piece(tube([(h, w * size, d * size, 0.01) for h, w, d in ((-0.05, 0.05, 0.05), (0.05, 0.075, 0.085), (0.18, 0.100, 0.105), (0.29, 0.060, 0.065))], stuff, 6), "head", NECK)


def hood(rows, border="accent", stuff="cloth", inside="inner", columns=8, thick=0.022):
    """Rows from below to the tip: height, half-width, half-depth, how far back, and the degrees from the
    front to its edge. The lowest ones lie on the shoulders."""
    table = np.array(rows, float)

    def surface(across, along):
        height, width, depth, back, opening = (np.interp(along, np.arange(len(table)), table[:, i]) for i in range(5))
        return around(opening + (360 - 2 * opening) * across, width, depth, height, back)
    us = np.array([0, 0.045, *np.linspace(0, 1, columns + 1)[1:-1], 0.955, 1])
    form = wrap(Pattern(us, np.arange(len(table), dtype=float), lambda u, _v: border if u < 0.045 or u > 0.955 else stuff), surface, thick, inside, back=False)
    return Piece(form, "head", NECK)


def mask(rows, marks, stuff="bone", cut="plate"):
    """A plate with a ridge down its middle. Rows from the chin up: height, half-width, how far the ridge
    and how far the edges stand forward. [marks] are (stuff, polygon) with x from the middle and
    heights, for the right half of the face. They lie on the plate, each above the one before, because
    cutting them into it would take five times as many triangles."""
    table = np.array(rows, float)

    def surface(x, height):
        width, ridge, edge = (np.interp(height, table[:, 0], table[:, i]) for i in (1, 2, 3))
        away = np.abs(x)
        return np.stack([x * width, height, -(ridge + (edge - ridge) * away ** 1.4)], axis=-1)
    form = wrap(Pattern(np.array([-1, -0.6, 0, 0.6, 1]), table[:, 0], stuff), surface, 0.03, back=False)
    for layer, (made_of, polygon) in enumerate(marks):
        x, height = np.array(polygon, float).T
        points = surface(x / np.interp(height, table[:, 0], table[:, 1]), height) - (0, 0, 0.005 + 0.0015 * layer)
        flat = np.cross(points[1] - points[0], points[2] - points[0])[2]
        mark = Form().add(points, [tuple(range(len(points)))[::1 if flat < 0 else -1]], made_of)
        form.merge(mark, *([mark.mirrored()] if x.min() > 0 else []))
    return Piece(form, "head", HEAD, cut)


def horn(path, widths, stuff="metal"):
    """The right one of two."""
    return pair(Piece(sweep(path, widths, stuff, (0, 0, -1), section=FIVE), "head", HEAD))


def flame(at, lean, ahead, long, wide, curl, stuff=("accent", "accent", "fire"), columns=5):
    """A lock of hair like a tongue of fire, leaning toward the side and to the front or back, in degrees. Its tip
    curls aside by [curl] of its length."""
    shares = np.array([0, 0.28, 0.62, 1.0])
    rows = [(long * share, wide * across, wide * across * 0.75) for share, across in zip(shares, (0.75, 1.0, 0.62, 0.03))]
    form = tube(rows, stuff, columns)
    up = form.points[:, 1] / long
    form.points[:, 0] += long * curl * (up ** 2 - 0.75 * up)
    a, b = np.radians(-lean), np.radians(ahead)
    side = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])
    back = np.array([[1, 0, 0], [0, np.cos(b), np.sin(b)], [0, -np.sin(b), np.cos(b)]])
    return form.moved(at, turn=side @ back)


# Weapons. Rows are how far from the hand, then half-widths.

def shaft(rows, stuff, columns=6, caps=(True, True)):
    return tube([(at, w, w) for at, w in rows], stuff, columns, caps).moved(turn=AHEAD)


def held(*forms, finish="cut"):
    return Piece(Form().merge(*forms), "grip_r", ITEM, finish)


def count(pieces):
    """Triangles of all of them."""
    return sum(len(face) - 2 for piece in pieces for face in piece.form.faces)
