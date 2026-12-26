"""What the Palimpsest is wrapped in: strips of parchment that were written on, one over its eyes and one that binds its
jaws. They lie on the measures of its body, move as the skin under them does, and some of their ends hang loose."""
import numpy as np

from characters import beast_parts as part
from characters.palimpsest_shape import FACE, FORE_LEG, HIND_LEG, JAW, TRUNK, dressed
from kit.body.skin import hanging, rigid
from kit.body.standard import Sheet
from kit.shapes.form import Form, unit
from kit.shapes.piece import Piece, pair

## Loose ends, at the flanks and at the cheeks. Outlines are as in kit.body.standard.Sheet.
FLANKS = Sheet("scrap", "torso", [72.0, 288.0], [(0.470, 0.158, 0.120, 0.010), (0.350, 0.166, 0.120, 0.016), (0.240, 0.172, 0.120, 0.030), (0.120, 0.176, 0.120, 0.050)])
CHEEKS = Sheet("fold", "head", [78.0, 282.0], [(0.450, 0.136, 0.100, -0.575), (0.340, 0.142, 0.100, -0.570), (0.240, 0.146, 0.100, -0.560), (0.150, 0.150, 0.100, -0.545)])
SHEETS = [FLANKS, CHEEKS]
OVER = 0.009 ## how high above the skin the strips lie
STEP = 360.0 / part.ROUND
SIDES = 6 ## of what goes around a leg
## Rings around the trunk: place along, how much further back it is at the belly than at the spine, width and stuff.
RINGS = [(-0.478, 0.030, 0.070, "paper"), (-0.398, -0.040, 0.074, "stained"), (-0.128, 0.016, 0.074, "paper"), (-0.046, -0.026, 0.074, "stained"), (0.046, 0.030, 0.070, "paper"), (0.136, -0.024, 0.074, "stained")]
## Around the legs: the leg, between which places on it, counted in its rings, and the stuff.
CUFFS = [(FORE_LEG, 0.75, 1.70, "paper"), (FORE_LEG, 2.50, 3.70, "stained"), (HIND_LEG, 1.70, 2.75, "paper")]
## Lines of writing: across a face of a strip, from and to, and at which share of its width.
LINES = [((0.10, 0.90), 0.32), ((0.10, 0.62), 0.70)]


def _strip(edges, stuff, written=(), closed=False):
    """Between two edges, given as rows of points with the outside to the left of the first one, or in any order if
    they are closed. The faces in [written] have writing on them."""
    one, two = (np.array(edge) for edge in edges)
    if closed and _winds_inward(one, two):
        one, two = two, one
    n, form = len(one), Form()
    form.add([*one, *two], [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n if closed else n - 1)], stuff)
    for face in written:
        a, b, c, d = one[face], one[(face + 1) % n], two[(face + 1) % n], two[face]
        out = unit(np.cross(c - a, d - b))
        for (start, end), middle in LINES:
            low, high = middle - 0.090, middle + 0.090
            form.add([(a + (b - a) * u) * (1 - v) + (d + (c - d) * u) * v + out * 0.004 for u, v in ((start, low), (end, low), (end, high), (start, high))], [(0, 1, 2, 3)], "ink")
    return form


def _winds_inward(one, two):
    onward = np.roll(one, -1, 0)
    return np.sum(np.cross(onward - one, two - one) * (one - one.mean(0))) < 0


def _on_trunk(place, degrees):
    """A place above a corner of the trunk's rings, or between two."""
    (at, one), (_at, two) = part.on_skin(TRUNK, place, degrees + 0.5), part.on_skin(TRUNK, place, degrees - 0.5)
    lean = np.interp(-place, [-ring[0] for ring in TRUNK.rings], TRUNK.lean)
    middle = np.interp(-place, [-ring[0] for ring in TRUNK.rings], [ring[1] for ring in TRUNK.rings])
    return at + unit(one + two) * OVER + (0, 0, (at[1] - middle) * lean)


def _with_spine(points):
    """Moves as the skin of the trunk does."""
    shares = [part.along_spine(TRUNK.bends, along) for along in points[:, 2]]
    return {name: np.array([each.get(name, 0.0) for each in shares]) for name in sorted({name for each in shares for name in each})}


def _ring(place, slant, wide, stuff):
    turns = np.arange(part.ROUND) * STEP
    edges = [[_on_trunk(place + side * wide / 2 - slant * np.cos(np.radians(turn)), turn) for turn in turns] for side in (1, -1)]
    return _strip(edges, stuff, (1, 2, 5, 6), True)


def _sash(front, behind, wide, stuff, written=()):
    """Over the back, where the legs leave no room for a ring. One side is further back than the other."""
    turns = np.array((-STEP, 0.0, STEP))
    places = np.linspace(front, behind, 3)
    return _strip([[_on_trunk(place + side * wide / 2, turn) for place, turn in zip(places, turns)] for side in (1, -1)], stuff, written)


def _cuff(leg, start, end, stuff):
    """Around a leg, at the measures of its rings."""
    middles = np.array([place for place, *_rest in leg.rings])
    ways = unit(np.gradient(middles, axis=0) * (0, 1, 1))
    turns = np.radians(np.arange(SIDES) * 360.0 / SIDES + 180.0 / SIDES)

    def ring(number):
        wide, deep = leg.rings[number][1] * 1.15 + OVER, leg.rings[number][2] * 1.15 + OVER
        return middles[number] + np.cos(turns)[:, None] * (wide, 0, 0) + np.sin(turns)[:, None] * np.cross((1, 0, 0), ways[number]) * deep

    def edge(at):
        low = int(at)
        return ring(low) * (1 - at + low) + ring(low + 1) * (at - low)
    form = _strip([edge(start), edge(end)], stuff, (SIDES - 1, 0), True)

    def weigh(points):
        numbers = np.interp(-points[:, 1], -middles[:, 1], np.arange(len(middles)))
        names = sorted({joint for moved in leg.moved_by for joint in moved})
        return {f"{name}_r": np.interp(numbers, np.arange(len(middles)), [moved.get(name, 0.0) for moved in leg.moved_by]) for name in names}
    return Piece(form, "floor", weigh)


def _blindfold():
    """Over both eyes and around to the back of the head, under the ears."""
    surface, edges = part.over_head(FACE), []
    for along, above, (high, back) in ((1.72, 0.020, (0.722, -0.350)), (2.02, 0.022, (0.692, -0.350)), (3.04, 0.011, (0.640, -0.350))):
        across = np.array((-0.72, -0.34, 0, 0.34, 0.72))
        middle = surface(np.array(0.0), np.array(along)) - (0, 0.070, -0.010)
        points = surface(across, along + 0.14 * across * (along < 2))
        points = points + unit(points - middle) * above
        edges.append([(-0.150, high, back), *points, (0.150, high, back)])
    form = _strip(edges[:2], "paper").merge(_strip(edges[1:], "paper", (0, 1, 4, 5)))
    return form


def _muzzle():
    """Binds the jaws."""
    face, jaw = np.array(FACE), np.array(JAW)

    def loop(ahead):
        ridge, wide, deep = (np.interp(ahead, face[:, 0], face[:, i]) for i in (1, 2, 3))
        edge, broad, low = (np.interp(ahead, jaw[:, 0], jaw[:, i]) for i in (1, 2, 3))
        half = [(0.62 * wide, ridge - 0.08 * deep), (1.10 * wide, ridge - 0.50 * deep), (max(wide, broad) * 1.08, edge), (broad * 0.76, edge - low - 0.010)]
        return [(x, y + 0.008, -ahead) for x, y in half] + [(-x, y + 0.008, -ahead) for x, y in half[::-1]]
    return _strip([loop(0.622), loop(0.552)], "stained", (0, 5), True)


def _end(sheet, wide, long, turned):
    """The loose end of a strip, which hangs down on the right. Its tip has the emblem's colour."""
    heights, across, deep, back = np.array(sheet.outline).T
    angle, rows = np.radians(sheet.columns[0]), []
    for share in np.array((0.0, 0.40, 0.78, 1.0)) * long:
        height, x, z, behind = (np.interp(share, np.linspace(0, 1, len(heights)), each) for each in (heights, across, deep, back))
        middle, half = np.array((np.sin(angle) * x, height, behind - np.cos(angle) * z)), wide * (1 - 0.15 * share)
        tip = 0.030 * (share == long)
        rows += [middle + (0.004, tip, -half), middle + (turned * share, -tip, half)]
    form = Form().add(rows, [(i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1) for i in range(3)], ["paper", "stained", "accent"])
    if np.cross(form.points[2] - form.points[0], form.points[1] - form.points[0])[0] < 0:
        form.faces = [face[::-1] for face in form.faces]
    behind = Form().add(form.points - (0.006, 0, 0), [face[::-1] for face in form.faces], ["stained", "stained", "lining"])
    return Piece(form.merge(behind), "floor", hanging(sheet), "cut")


def pieces():
    trunk = Form().merge(*(_ring(*ring) for ring in RINGS), _sash(-0.345, -0.215, 0.060, "paper"), _sash(0.225, 0.300, 0.074, "paper", (0, 1)))
    return [Piece(trunk, "floor", _with_spine, "cut"), *(each for cuff in CUFFS for each in pair(_cuff(*cuff))),
            *dressed([Piece(_blindfold(), "floor", rigid("head"), "cut"), Piece(_muzzle(), "floor", rigid("head"), "cut")]),
            *pair(_end(FLANKS, 0.034, 1.0, 0.020)), *pair(_end(CHEEKS, 0.026, 0.95, 0.014))]
