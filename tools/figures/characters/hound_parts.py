"""Parts of the Hound, all measured from the floor between its feet. Its skin is one mesh of rings:
those of the trunk lie one behind the other, and each leg grows out of an opening in its side."""
import numpy as np

from characters.foe_parts import spike
from kit.body.skin import rigid, smooth
from kit.shapes.form import Form, sweep, unit
from kit.shapes.net import Net
from kit.shapes.patch import Pattern, wrap
from kit.shapes.piece import Piece, pair

LONGER = 0.15 ## metres that lie between the front and the hind legs beyond the length its numbers were written for


def back(along):
    """Where a place along the body lies once the body is longer: all behind the ribs moves back."""
    return along + LONGER * float(np.clip((along + 0.10) / 0.11, 0.0, 1.0))


def longer(place):
    x, y, along = place
    return x, y, back(along)


ROUND = 8 ## points of a ring of the trunk, from the spine toward the right
SIX = np.radians(np.arange(6) * 60.0 + 30.0)
FIVE = [(np.cos(a), np.sin(a)) for a in np.linspace(0, 2 * np.pi, 6)[:-1]]

## From the tail to inside of the head: place along, height of the middle, half-width, how far up and how far down.
TRUNK = [(back(along), *ring) for along, *ring in [
    (0.270, 0.475, 0.034, 0.030, 0.034), (0.232, 0.460, 0.074, 0.050, 0.062), (0.165, 0.450, 0.110, 0.082, 0.100), (0.080, 0.465, 0.094, 0.080, 0.086),
    (0.010, 0.490, 0.084, 0.076, 0.074), (-0.030, 0.496, 0.092, 0.084, 0.088), (-0.068, 0.507, 0.114, 0.103, 0.115), (-0.140, 0.520, 0.144, 0.128, 0.155), (-0.220, 0.530, 0.150, 0.130, 0.165),
    (-0.300, 0.545, 0.118, 0.104, 0.135), (-0.360, 0.560, 0.090, 0.084, 0.095), (-0.415, 0.565, 0.070, 0.068, 0.070),
]]
LEAN = [0, 0, 0, 0, 0, 0, 0, 0, 0.05, 0.12, 0.2, 0.2] ## how far a ring leans back with the neck, as a share of its height
HIND, FORE = (1, 3), (7, 9) ## the rings between which legs begin, on the side of the third face
## Rings of legs, downward: place, half-width, half-depth and what the ring above it is made of.
FORE_LEG = [
    ((0.152, 0.410, -0.225), 0.058, 0.088, "hide"), ((0.150, 0.325, -0.175), 0.046, 0.060, "hide"), ((0.140, 0.225, -0.190), 0.035, 0.043, "hide"),
    ((0.138, 0.130, -0.204), 0.036, 0.042, "dark"), ((0.139, 0.088, -0.222), 0.046, 0.056, "dark"), ((0.142, 0.048, -0.262), 0.070, 0.088, "dark"), ((0.142, 0.002, -0.270), 0.073, 0.094, "dark"),
]
HIND_LEG = [(longer(place), *ring) for place, *ring in [
    ((0.124, 0.365, 0.122), 0.058, 0.090, "hide"), ((0.130, 0.290, 0.088), 0.046, 0.066, "hide"), ((0.118, 0.225, 0.155), 0.030, 0.038, "hide"),
    ((0.112, 0.168, 0.230), 0.026, 0.032, "dark"), ((0.112, 0.090, 0.208), 0.030, 0.034, "dark"), ((0.114, 0.042, 0.168), 0.052, 0.068, "dark"), ((0.114, 0.002, 0.160), 0.055, 0.073, "dark"),
]]
FORE_JOINTS = [{"arm": 0.75, "shoulder": 0.25}, {"arm": 0.5, "fore": 0.5}, {"fore": 1}, {"fore": 0.55, "hand": 0.45}, {"hand": 1}, {"hand": 0.45, "fingers": 0.55}, {"hand": 0.45, "fingers": 0.55}]
HIND_JOINTS = [{"leg": 1}, {"leg": 0.5, "shin": 0.5}, {"shin": 1}, {"shin": 0.5, "foot": 0.5}, {"foot": 1}, {"foot": 0.45, "toes": 0.55}, {"foot": 0.45, "toes": 0.55}]


# The skin

def skin():
    net, joints = Net(), []
    loops = []
    for (along, height, wide, up, down), lean in zip(TRUNK, LEAN):
        angle = np.radians(np.arange(ROUND) * 360.0 / ROUND)
        rise = np.cos(angle) * np.where(np.cos(angle) > 0, up, down)
        loops.append(net.add(np.stack([np.sin(angle) * wide, height + rise, along + rise * lean], axis=-1)))
        joints += [_along_spine(along)] * ROUND
    openings = {(ring, face) for start, end in (HIND, FORE) for ring in range(start, end) for face in (2, 5)}
    for ring, (one, two) in enumerate(zip(loops, loops[1:])):
        for i in range(ROUND):
            if (ring, i) not in openings:
                j = (i + 1) % ROUND
                net.face((one[i], one[j], two[j], two[i]), "hide")
    net.face(loops[0][::-1], "hide")
    for (start, end), rings, moved_by in ((HIND, HIND_LEG, HIND_JOINTS), (FORE, FORE_LEG, FORE_JOINTS)):
        for face, side, sign in ((2, "r", 1), (5, "l", -1)):
            above, middle, below = loops[start], loops[start + 1], loops[end]
            edge = [above[face], above[face + 1], middle[face + 1], below[face + 1], below[face], middle[face]]
            joints += _leg(net, edge, rings, moved_by, side, sign)
            _give_way(joints, edge, moved_by[0], side)
    names = sorted({name for each in joints for name in each})
    shares = np.array([[each.get(name, 0.0) for name in names] for each in joints])
    form, kept = net.form(lambda tag: tag)
    weights = dict(zip(names, (shares / shares.sum(1, keepdims=True))[kept].T))
    return Piece(form, "floor", lambda _points: weights, whole=True)


def _leg(net, edge, rings, moved_by, side, sign):
    middles = np.array([place for place, *_rest in rings]) * (sign, 1, 1)
    ways = unit(np.gradient(middles, axis=0) * (0, 1, 1))
    ways[-2:] = (0, -1, 0) # the sole lies flat
    last, joints = edge, []
    for (_place, wide, deep, stuff), middle, way, moved in zip(rings, middles, ways, moved_by):
        ahead = np.cross((1, 0, 0), way)
        ring = middle + np.cos(SIX)[:, None] * (wide, 0, 0) + np.sin(SIX)[:, None] * ahead * deep
        last_loop, ring = last, _begun_like(net, last, ring)
        last = net.add(ring)
        net.bridge(last_loop, last, lambda _step, stuff=stuff: stuff)
        joints += [{f"{joint}_{side}": share for joint, share in moved.items()}] * len(ring)
    net.face(last, "dark")
    return joints


def _begun_like(net, loop, ring):
    """The same ring, in the direction and from the point that lie best to a loop."""
    def twist(points):
        here = np.array([net.points[i] for i in loop])
        return np.linalg.norm((points - points.mean(0)) - (here - here.mean(0)), axis=1).sum()
    return min((np.roll(way, -by, 0) for way in (ring, ring[::-1]) for by in range(len(ring))), key=twist)


def _give_way(joints, edge, moved, side):
    """The skin around a leg goes along with it halfway."""
    for point in edge:
        joints[point] = {name: share * 0.55 for name, share in joints[point].items()} | {f"{joint}_{side}": share * 0.45 for joint, share in moved.items()}


def _along_spine(along):
    """Which joints of the trunk move a ring."""
    shares, left = {}, 1.0
    for joint, begins, reach in (("neck", -0.310, 0.03), ("torso", back(-0.085), 0.05), ("waist", back(0.030), 0.05)):
        share = float(smooth(begins + reach, begins - reach, along)) * left
        if share:
            shares[joint] = share
        left -= share
    return shares | ({"hips": left} if left > 0 else {})


def claws():
    """Three on each paw, larger in front."""
    result = []
    for joint, rings, long in (("fingers_r", FORE_LEG, 0.090), ("toes_r", HIND_LEG, 0.060)):
        (x, _y, z), wide, deep, _stuff = rings[-1]
        for turn in (-0.75, 0.0, 0.75):
            at = (x + turn * wide, 0.024, z - deep * (0.93 - 0.18 * abs(turn)))
            result.append(Piece(spike(at, (turn * 0.35, -0.34, -1), long, 0.019, "metal"), "floor", rigid(joint), "cut"))
    return pair(*result)


# The head, measured from its joint and turned with it

def _across(rows):
    """A surface over a long head. Rows from the brow to the nose: place ahead, height of its ridge, half-width,
    and how far down its sides reach. Across goes from -1 to 1."""
    table = np.array(rows, float)

    def surface(across, along):
        ahead, ridge, wide, deep = (np.interp(along, np.arange(len(table)), table[:, i]) for i in range(4))
        away = np.abs(across)
        flat = np.interp(away, [0, 0.34, 0.72, 1], [0, 0.62, 1.0, 0.86])
        down = np.interp(away, [0, 0.34, 0.72, 1], [0, 0.10, 0.52, 1.0])
        return np.stack([np.sign(across) * flat * wide, ridge - down * deep, -ahead], axis=-1)
    return surface


def face(rows, marks, stuff="hide"):
    """The face: the upper half of the head, from the brow to the nose. [marks] are (stuff, polygon) for its right half,
    across and along, which lie on it."""
    surface = _across(rows)
    form = wrap(Pattern(np.array([-1, -0.72, -0.34, 0, 0.34, 0.72, 1]), np.arange(len(rows), dtype=float), stuff), surface, 0.016, "inner", back=False)
    for layer, (made_of, polygon) in enumerate(marks):
        across, along = np.array(polygon, float).T
        points = surface(across, along)
        flat = unit(np.cross(points[1] - points[0], points[2] - points[0]))
        out = flat if flat[0] + flat[1] > 0 else -flat
        points = points + out * (0.006 + 0.003 * layer)
        turned = tuple(range(len(points)))[::1 if flat @ out > 0 else -1]
        mark = Form().add(points, [turned], made_of)
        form.merge(mark, mark.mirrored())
    return form


def nose(at, wide, deep, high):
    """A dark wedge at the end of the muzzle, given by the middle of its upper edge."""
    x, y, z = at
    points = [(x - wide, y, z), (x + wide, y, z), (x, y - high, z - deep * 0.2), (x - wide * 0.6, y + high * 0.12, z + deep), (x + wide * 0.6, y + high * 0.12, z + deep)]
    return Form().add(points, [(0, 1, 2), (0, 3, 4, 1), (0, 2, 3), (1, 4, 2)], "inner").outward()


def jaw(rows, stuff="hide"):
    """The lower half, open above: place ahead, height of its edge, half-width and how deep."""
    sections = [[(-w, y, -z), (-w * 0.7, y - d, -z), (w * 0.7, y - d, -z), (w, y, -z)] for z, y, w, d in rows]
    points = np.array(sections).reshape(-1, 3)
    faces, kinds = [], []
    for s in range(len(rows) - 1):
        a, b = s * 4, s * 4 + 4
        faces += [(a + i, a + i + 1, b + i + 1, b + i) for i in range(3)] + [(a + 3, a, b, b + 3)]
        kinds += [stuff] * 3 + ["inner"]
    end = len(points) - 4
    return Form().add(points, faces + [(3, 2, 1, 0), (end, end + 1, end + 2, end + 3)], kinds + [stuff] * 2).outward()


def teeth(places, way, stuff="metal"):
    """The right row and the left one: [places] are (point, length, width)."""
    form = Form().merge(*(spike(at, (0.10, way, -0.10), long, wide, stuff, 3) for at, long, wide in places))
    return Form().merge(form, form.mirrored())


def ear(root, middle, tip, wide):
    """A pointed ear laid back, hollow on the side that looks outward."""
    root, middle, tip = (np.array(place, float) for place in (root, middle, tip))
    across = unit(np.cross(tip - root, (1, 0.3, 0)))
    out = unit(np.cross(across, tip - root))
    out = out if out[0] > 0 else -out
    points = [root - across * wide, root + across * wide, middle - across * wide * 0.85, middle + across * wide * 0.75, tip, root - out * wide * 0.8, (root + middle) / 2 + out * 0.002]
    outer = [(0, 5, 2), (5, 1, 3), (5, 3, 2), (2, 3, 4)]
    inner = [(0, 6, 1), (0, 2, 6), (1, 6, 3), (6, 2, 3), (2, 4, 3)]
    form = Form().add(points, outer, "hair").outward()
    hollow = Form().add(points, inner, "inner")
    middles = [np.cross(hollow.points[b] - hollow.points[a], hollow.points[c] - hollow.points[a]) @ out for a, b, c in inner]
    hollow.faces = [face if ahead > 0 else face[::-1] for face, ahead in zip(inner, middles)]
    return form.merge(hollow)


# Fur

def tuft(at, out, back, long, wide, tip="hair"):
    """A lock of coarse fur: three-sided, bent from [out] of the skin to [back] along it, ending in [tip]."""
    at, out, back = np.asarray(at, float), unit(np.asarray(out, float)), unit(np.asarray(back, float))
    side = unit(np.cross(back, out))
    bend, end = at + (out * 0.38 + back * 0.42) * long, at + (out * 0.42 + back * 1.00) * long
    ring = [side * wide - back * wide * 0.4, -side * wide - back * wide * 0.4, back * wide]
    low, high = [at - out * 0.020 + each for each in ring], [bend + each * 0.75 for each in ring]
    faces = [(i, (i + 1) % 3, (i + 1) % 3 + 3, i + 3) for i in range(3)] + [(i + 3, (i + 1) % 3 + 3, 6) for i in range(3)]
    return Form().add([*low, *high, end], faces, ["hair"] * 3 + [tip] * 3).outward()


def mane(rows):
    """Locks that stand out of the trunk. Each row is (place along before back(), degrees from the spine to the right,
    length, width, what the tips are made of). What does not lie on the spine grows on both sides."""
    form = Form()
    for along, degrees, long, wide, tip in rows:
        along = back(along)
        height, across, up, down = (np.interp(-along, [-ring[0] for ring in TRUNK], [ring[i] for ring in TRUNK]) for i in range(1, 5))
        for turn in {np.radians(degrees), -np.radians(degrees)} if degrees % 180 else {np.radians(degrees)}:
            rise = np.cos(turn)
            high = up if rise > 0 else down
            at = np.array((np.sin(turn) * across, height + rise * high, along)) * (0.96, 1, 1)
            out = (np.sin(turn) / across, rise / high, 0)
            form.merge(tuft(at, out, (0, -0.25 * np.sin(turn) ** 2, 1), long, wide, tip))
    return form
