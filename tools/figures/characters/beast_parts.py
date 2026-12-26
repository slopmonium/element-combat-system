"""Parts of beasts, all measured from the floor between their feet. The skin is one mesh of rings: those
of the trunk lie one behind the other, and each leg grows out of an opening in its side."""
from dataclasses import dataclass

import numpy as np

from characters.foe_parts import spike
from kit.body.skin import rigid, smooth
from kit.shapes.form import Form, sweep, unit
from kit.shapes.net import Net
from kit.shapes.patch import Pattern, wrap
from kit.shapes.piece import Piece, pair

ROUND = 8 ## points of a ring of the trunk, from the spine toward the right
FIVE = [(np.cos(a), np.sin(a)) for a in np.linspace(0, 2 * np.pi, 6)[:-1]]

# The skin

@dataclass(frozen=True)
class Leg:
    """The right one of two legs. It grows out of an opening in the side of the trunk."""
    ## The first and the last ring of the trunk that the opening lies between.
    opening: tuple
    ## From the opening down to the sole: place, half-width, half-depth and what the ring above it is made of.
    rings: list
    ## Which joints move each ring, and how much, without the side in their names.
    moved_by: list
    ## The faces of a ring of the trunk that are open, on its right.
    faces: tuple = (2,)


@dataclass(frozen=True)
class Trunk:
    ## From the tail to inside of the head: place along, height of the middle, half-width, how far up and how far down.
    rings: list
    ## How far each ring leans back with the neck, as a share of its height.
    lean: list
    ## The joints ahead of the hips, from the neck back: name, where it begins and over what length it fades in.
    bends: list


def skin(trunk, legs):
    net, joints, loops = Net(), [], []
    for (along, height, wide, up, down), lean in zip(trunk.rings, trunk.lean):
        angle = np.radians(np.arange(ROUND) * 360.0 / ROUND)
        rise = np.cos(angle) * np.where(np.cos(angle) > 0, up, down)
        loops.append(net.add(np.stack([np.sin(angle) * wide, height + rise, along + rise * lean], axis=-1)))
        joints += [along_spine(trunk.bends, along)] * ROUND
    openings = {(ring, face) for leg in legs for ring in range(*leg.opening) for right in leg.faces for face in (right, ROUND - 1 - right)}
    for ring, (one, two) in enumerate(zip(loops, loops[1:])):
        for i in range(ROUND):
            if (ring, i) not in openings:
                j = (i + 1) % ROUND
                net.face((one[i], one[j], two[j], two[i]), "hide")
    net.face(loops[0][::-1], "hide")
    for leg in legs:
        for side, sign in (("r", 1), ("l", -1)):
            edge = _edge(loops[leg.opening[0]:leg.opening[1] + 1], leg.faces if side == "r" else [ROUND - 1 - face for face in leg.faces[::-1]])
            joints += _leg(net, edge, leg, side, sign)
            _give_way(joints, edge, leg.moved_by[0], side)
    names = sorted({name for each in joints for name in each})
    shares = np.array([[each.get(name, 0.0) for name in names] for each in joints])
    form, kept = net.form(lambda tag: tag)
    weights = dict(zip(names, (shares / shares.sum(1, keepdims=True))[kept].T))
    return Piece(form, "floor", lambda _points: weights, whole=True)


def _edge(loops, faces):
    """The points around an opening, in order."""
    across = [*faces, faces[-1] + 1]
    return [loops[0][i] for i in across] + [loop[across[-1]] for loop in loops[1:-1]] + [loops[-1][i] for i in across[::-1]] + [loop[across[0]] for loop in loops[-2:0:-1]]


def _leg(net, edge, leg, side, sign):
    middles = np.array([place for place, *_rest in leg.rings]) * (sign, 1, 1)
    ways = unit(np.gradient(middles, axis=0) * (0, 1, 1))
    ways[-2:] = (0, -1, 0) # the sole lies flat
    turns = np.radians((np.arange(len(edge)) + 0.5) * 360.0 / len(edge))
    last, joints = edge, []
    for (_place, wide, deep, stuff), middle, way, moved in zip(leg.rings, middles, ways, leg.moved_by):
        ahead = np.cross((1, 0, 0), way)
        ring = middle + np.cos(turns)[:, None] * (wide, 0, 0) + np.sin(turns)[:, None] * ahead * deep
        last_loop, ring = last, _begun_like(net, last, ring)
        last = net.add(ring)
        net.bridge(last_loop, last, lambda _step, stuff=stuff: stuff)
        joints += [{f"{joint}_{side}": share for joint, share in moved.items()}] * len(ring)
    net.face(last, "dark")
    return joints


def _begun_like(net, loop, ring):
    """The same ring, in the direction of a loop and from the point that lies best to it."""
    here = np.array([net.points[i] for i in loop])
    onward = ring.mean(0) - here.mean(0)
    if (_facing(ring) @ onward > 0) != (_facing(here) @ onward > 0): # or the leg would be inside out
        ring = ring[::-1]

    def twist(points):
        return np.linalg.norm((points - points.mean(0)) - (here - here.mean(0)), axis=1).sum()
    return min((np.roll(ring, -by, 0) for by in range(len(ring))), key=twist)


def _facing(ring):
    """The direction from which a ring runs counterclockwise."""
    spokes = ring - ring.mean(0)
    return np.cross(spokes, np.roll(spokes, -1, 0)).sum(0)


def _give_way(joints, edge, moved, side):
    """The skin around a leg goes along with it halfway."""
    for point in edge:
        joints[point] = {name: share * 0.55 for name, share in joints[point].items()} | {f"{joint}_{side}": share * 0.45 for joint, share in moved.items()}


def along_spine(bends, along):
    """Which joints of the trunk move a ring."""
    shares, left = {}, 1.0
    for joint, begins, reach in bends:
        share = float(smooth(begins + reach, begins - reach, along)) * left
        if share:
            shares[joint] = share
        left -= share
    return shares | ({"hips": left} if left > 0 else {})


def on_skin(trunk, place, degrees):
    """A place on the flat faces of the trunk, and which way is out."""
    def ring(turn):
        height, wide, up, down = (np.interp(-place, [-each[0] for each in trunk.rings], [each[i] for each in trunk.rings]) for i in range(1, 5))
        rise = np.cos(np.radians(turn))
        return np.array((np.sin(np.radians(turn)) * wide, height + rise * (up if rise > 0 else down), place))
    step = 360.0 / ROUND
    before = np.floor(degrees / step) * step
    one, two = ring(before), ring(before + step)
    way = two - one
    out = np.array((way[1], -way[0], 0.0))
    out = out / np.linalg.norm(out)
    return one + way * (degrees - before) / step, out if out @ (one - (0, one[1], one[2]) + (0, np.cos(np.radians(degrees)), 0)) > 0 else -out


def claws(leg, joint, long, wide=0.019):
    """Three on each of two paws, which end in [joint]."""
    (x, _y, z), across, deep, _stuff = leg.rings[-1]
    result = []
    for turn in (-0.75, 0.0, 0.75):
        at = (x + turn * across, 0.024, z - deep * (0.93 - 0.18 * abs(turn)))
        result.append(Piece(spike(at, (turn * 0.35, -0.34, -1), long, wide, "metal"), "floor", rigid(joint), "cut"))
    return pair(*result)


# The head, measured from its joint and turned with it

def over_head(rows):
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
    surface = over_head(rows)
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

def tuft(at, out, back, long, wide, tip="hair", lift=1.0):
    """A lock of coarse fur: three-sided, bent from [out] of the skin to [back] along it, ending in [tip]. With less
    [lift] it lies flatter."""
    at, out, back = np.asarray(at, float), unit(np.asarray(out, float)), unit(np.asarray(back, float))
    side = unit(np.cross(back, out))
    bend, end = at + (out * 0.38 * lift + back * 0.42) * long, at + (out * 0.42 * lift + back * 1.00) * long
    ring = [side * wide - back * wide * 0.4, -side * wide - back * wide * 0.4, back * wide]
    low, high = [at - out * 0.020 + each for each in ring], [bend + each * 0.75 for each in ring]
    faces = [(i, (i + 1) % 3, (i + 1) % 3 + 3, i + 3) for i in range(3)] + [(i + 3, (i + 1) % 3 + 3, 6) for i in range(3)]
    return Form().add([*low, *high, end], faces, ["hair"] * 3 + [tip] * 3).outward()


def mane(trunk, rows, lift=1.0):
    """Locks that stand out of the trunk. Each row is (place along, degrees from the spine to the right,
    length, width, what the tips are made of). What does not lie on the spine grows on both sides."""
    form = Form()
    for along, degrees, long, wide, tip in rows:
        height, across, up, down = (np.interp(-along, [-ring[0] for ring in trunk.rings], [ring[i] for ring in trunk.rings]) for i in range(1, 5))
        for turn in {np.radians(degrees), -np.radians(degrees)} if degrees % 180 else {np.radians(degrees)}:
            rise = np.cos(turn)
            high = up if rise > 0 else down
            at = np.array((np.sin(turn) * across, height + rise * high, along)) * (0.96, 1, 1)
            out = (np.sin(turn) / across, rise / high, 0)
            form.merge(tuft(at, out, (0, -0.25 * np.sin(turn) ** 2, 1), long, wide, tip, lift))
    return form
