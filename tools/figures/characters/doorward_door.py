"""What the Doorward hides behind: the front door of a house, frame and gable and all, strapped to the forearm like a
shield, and a quilt over head and shoulders. The door has a window to look through, which is a real one."""
import numpy as np

from characters import foe_parts as foe
from kit.body.skin import rigid, smooth
from kit.parts.shields import BAR, TO_ARM, TURNED
from kit.shapes.form import Form, sweep
from kit.shapes.piece import Piece

## The door is drawn with its face to -Z, seen from the hand that holds it.
WIDE, LOW, HIGH, THICK = 0.290, -0.820, 0.620, 0.020
WINDOW = (0.145, 0.405, 0.570) ## half as wide, from and to
FRAME = 0.055
FRONT = -0.030


def _box(low, high, stuff):
    (a, b, c), (d, e, f) = low, high
    points = [(a, b, c), (d, b, c), (d, e, c), (a, e, c), (a, b, f), (d, b, f), (d, e, f), (a, e, f)]
    return Form().add(points, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], stuff).outward()


def _planks():
    """Four, painted in front and bare behind. The two in the middle leave the window open."""
    form, xs = Form(), np.linspace(-WIDE, WIDE, 5)
    half, low, high = WINDOW
    for number, (left, right) in enumerate(zip(xs, xs[1:])):
        out = FRONT - (0.0, 0.010)[number % 2]
        for bottom, top in ([(LOW, HIGH)] if number in (0, 3) else [(LOW, low), (high, HIGH)]):
            front = [(left, bottom, out), (right, bottom, out), (right, top, out), (left, top, out)]
            back = [(x, y, FRONT + THICK) for x, y, _z in front]
            form.add(front, [(3, 2, 1, 0)], "accent", 1.0 if number % 2 else 0.86).add(back, [(0, 1, 2, 3)], "wood")
            inward = 1 if number == 1 else 0 # a dark line where two planks meet
            if number % 2:
                form.add([front[1], front[2], (right, top, FRONT), (right, bottom, FRONT)], [(0, 1, 2, 3)], "inner")
                form.add([front[0], front[3], (left, top, FRONT), (left, bottom, FRONT)], [(3, 2, 1, 0)], "inner")
    return form


def _window():
    """A frame around it, and one bar across."""
    half, low, high = WINDOW
    form = Form()
    for a, b in (((-half - 0.022, low - 0.030, FRONT - 0.034), (half + 0.022, low, FRONT + 0.026)), ((-half - 0.022, high, FRONT - 0.034), (half + 0.022, high + 0.030, FRONT + 0.026)), ((-half - 0.022, low, FRONT - 0.034), (-half, high, FRONT + 0.026)), ((half, low, FRONT - 0.034), (half + 0.022, high, FRONT + 0.026))):
        form.merge(_box(a, b, "plank"))
    return form


def _frame():
    """Posts, a step below and a gable above, which the door brought along from its house."""
    form = Form()
    for side in (-1, 1):
        x = sorted((side * (WIDE - 0.006), side * (WIDE + FRAME)))
        form.merge(_box((x[0], LOW - 0.030, FRONT - 0.026), (x[1], HIGH - 0.050, FRONT + 0.036), "wood"))
    form.merge(_box((-WIDE, LOW - 0.030, FRONT - 0.020), (WIDE, LOW + 0.040, FRONT + 0.030), "wood"))
    foot, tip, reach = HIGH - 0.010, HIGH + 0.215, WIDE + FRAME + 0.075
    for z, way in ((FRONT - 0.022, 1), (FRONT + 0.030, -1)):
        form.add([(-WIDE - FRAME, foot, z), (0, tip, z), (WIDE + FRAME, foot, z)], [(0, 1, 2)[::way]], "wood" if way < 0 else "plank")
    for side in (-1, 1): # the roof
        ends = [np.array((0, tip + 0.050)), np.array((side * reach, foot - 0.020)), np.array((side * reach, foot - 0.065)), np.array((0, tip - 0.002))]
        points = [(x, y, z) for z in (FRONT - 0.090, FRONT + 0.075) for x, y in ends]
        form.merge(Form().add(points, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6)], ["trim", "trim", "tile", "tile", "wood"]).outward())
    return form


def _irons():
    """Two long hinges, a knocker and a latch."""
    form = Form()
    for y in (0.260, -0.520):
        out = FRONT - 0.018
        outline = [(-WIDE, y - 0.030), (0.120, y - 0.026), (0.210, y), (0.120, y + 0.026), (-WIDE, y + 0.030)]
        n = len(outline)
        points = [(x, h, z) for z in (out, FRONT + 0.002) for x, h in outline]
        form.merge(Form().add(points, [tuple(range(n)), *((i, i + 1, n + i + 1, n + i) for i in range(n - 1))], "iron").outward())
    ring = [(np.cos(a) * 0.060, 0.090 + np.sin(a) * 0.060, FRONT - 0.040) for a in np.linspace(0, 2 * np.pi, 7)[:-1]]
    form.merge(sweep(ring, 0.017, "trim", (0, 0, -1), section=[(1, 0), (0, 1), (-1, 0)], loop=True), foe.spike((0, 0.155, FRONT - 0.006), (0, 0, -1), 0.060, 0.036, "trim"))
    return form.merge(_box((0.195, -0.090, FRONT - 0.050), (0.225, 0.040, FRONT - 0.008), "trim"))


def _straps():
    form = Form()
    for x in (0.010, -0.125):
        form.merge(sweep([(x, 0.090, FRONT + 0.02), (x, 0.060, 0.058), (x, -0.060, 0.058), (x, -0.090, FRONT + 0.02)], [0.013] * 4, "leather", (1, 0, 0), 0.8, foe.SQUARE))
    return form


def _door():
    form = Form().merge(_planks(), _window(), _frame(), _irons(), _straps())
    return Piece(form.moved(by=-BAR).moved(turn=TO_ARM @ TURNED), "grip_l", rigid("item_l"), "cut")


def _hanging_over_arms(points):
    """The hem is held out by the arms, but does not go wherever they do."""
    share = smooth(0.09, 0.22, np.abs(points[:, 0]))
    lower, right = smooth(1.40, 1.10, points[:, 1]), points[:, 0] > 0
    result = {"torso": 1 - share * (0.80 - 0.30 * lower)}
    for side, here in (("r", right), ("l", ~right)):
        result[f"pauldron_{side}"] = share * here * (0.80 - 0.30 * lower)
    return result


def _quilt():
    """Over the shoulders and down to the hips, heavy, mended and with a thick hem."""
    rows = [(0.500, 0.098, 0.100, 0.010), (0.450, 0.200, 0.152, 0.012), (0.330, 0.276, 0.204, 0.016), (0.150, 0.316, 0.240, 0.024), (0.050, 0.334, 0.260, 0.032), (-0.040, 0.350, 0.272, 0.036)]
    columns = 10
    form = foe.tube(rows, ("quilt", "quilt", "quilt", "accent", "quilt"), columns, start=18)
    for band, column in ((1, 3), (2, 6), (2, 1), (1, 8), (4, 4)): # where it was mended
        form.stuff[band * columns + column] = "patch"
    form.points[-columns::2, 1] += 0.034
    return Piece(foe.lined(form, "patch", 0.012, 0.16), "torso", _hanging_over_arms)


def _shawl():
    """The same quilt drawn over the head."""
    rows = [(-0.110, 0.196, 0.190, 0.012, 20), (0.010, 0.142, 0.166, 0.020, 42), (0.130, 0.142, 0.188, 0.022, 50), (0.260, 0.130, 0.184, 0.034, 48), (0.350, 0.074, 0.110, 0.046, 40), (0.372, 0.006, 0.010, 0.060, 30)]
    return foe.hood(rows, "accent", "quilt", "patch", 6, 0.026)


def pieces():
    return [_door(), _quilt(), _shawl()]
