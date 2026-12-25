"""The Homestead: an ancient tortoise that carries a cottage on its shell, with a bit of meadow around it and
a lantern that hangs out over its head. The roof, the lamps and what is painted on its shell have the emblem's
colour."""
import numpy as np

from characters import beast_parts as part
from characters.foe_parts import SQUARE
from characters.homestead_shape import FORE_LEG, HIND_LEG, TRUNK, shell
from kit.body.beast import Beast
from kit.body.skin import along, rigid
from kit.character import Character
from kit.shapes.form import Form, sweep, unit
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

SIZE = 4.0 ## how many times its measures it is tall: its chimney ends 3.2 metres above the ground
SIDES = 10 ## of the shell

TAIL = [(0, 0.270, 0.360), (0, 0.250, 0.430), (0, 0.205, 0.485), (0, 0.160, 0.505)]
BODY = Beast(size=SIZE, joints={
    "hips": ("", (0, 0.262, 0.240), (0, 0.264, 0.080)), "waist": ("hips", (0, 0.264, 0.080), (0, 0.266, -0.080)), "torso": ("waist", (0, 0.266, -0.080), (0, 0.290, -0.390)),
    "neck": ("torso", (0, 0.290, -0.390), (0, 0.350, -0.545)), "head": ("neck", (0, 0.350, -0.545), (0, 0.345, -0.740)),
    "shoulder_r": ("torso", (0.120, 0.290, -0.190), (0.205, 0.250, -0.235)), "arm_r": ("shoulder_r", (0.205, 0.250, -0.235), (0.252, 0.155, -0.198)),
    "fore_r": ("arm_r", (0.252, 0.155, -0.198), (0.250, 0.070, -0.232)), "hand_r": ("fore_r", (0.250, 0.070, -0.232), (0.250, 0.028, -0.262)),
    "fingers_r": ("hand_r", (0.250, 0.028, -0.262), (0.250, 0.018, -0.345)),
    "leg_r": ("hips", (0.185, 0.245, 0.252), (0.232, 0.150, 0.215)), "shin_r": ("leg_r", (0.232, 0.150, 0.215), (0.228, 0.070, 0.266)),
    "foot_r": ("shin_r", (0.228, 0.070, 0.266), (0.228, 0.028, 0.236)), "toes_r": ("foot_r", (0.228, 0.028, 0.236), (0.228, 0.018, 0.160)),
    "jaw": ("head", (0, 0.336, -0.575), (0, 0.300, -0.735)), "tail_root": ("hips", TAIL[0], TAIL[2]),
    "lamp": ("waist", (0, 0.640, -0.420), (0, 0.560, -0.420)),
})
HOUSE = rigid("waist") ## the shell and all that stands on it

# The head

## From the brow to the beak, see beast_parts.
FACE = [(0.540, 0.420, 0.070, 0.082), (0.585, 0.436, 0.092, 0.108), (0.640, 0.424, 0.094, 0.106), (0.700, 0.396, 0.074, 0.084), (0.752, 0.362, 0.044, 0.066), (0.768, 0.318, 0.012, 0.030)]
SOCKET = [(0.42, 2.70), (0.56, 1.80), (0.80, 1.80), (0.76, 2.60)]
EYE = [(0.47, 2.58), (0.58, 2.08), (0.74, 2.02), (0.72, 2.46)]
LID = [(0.042, 0.398, -0.716), (0.066, 0.400, -0.682), (0.082, 0.394, -0.638), (0.086, 0.372, -0.592)]
BEAK = [(0, 0.376, -0.728), (0, 0.366, -0.756), (0, 0.334, -0.776), (0, 0.296, -0.774)]
JAW = [(0.545, 0.336, 0.066, 0.050), (0.600, 0.330, 0.080, 0.050), (0.665, 0.318, 0.070, 0.044), (0.738, 0.306, 0.036, 0.026)]
## Moss that hangs from its chin: aside, along, length and width.
MOSS = [(0.0, -0.690, 0.075, 0.030), (0.034, -0.650, 0.070, 0.030), (0.050, -0.600, 0.055, 0.028)]


def _head():
    skull = sweep([(0, 0.350, -0.505), (0, 0.366, -0.530), (0, 0.374, -0.562), (0, 0.370, -0.600), (0, 0.366, -0.625)], [0.05, 0.074, 0.084, 0.082, 0.05], "hide", (0, 1, 0), 0.80, part.FIVE)
    mouth = sweep([(0, 0.336, -0.540), (0, 0.336, -0.600), (0, 0.330, -0.680), (0, 0.322, -0.742)], [0.05, 0.074, 0.062, 0.02], "inner", (0, 1, 0), 0.45, part.FIVE)
    lid = sweep(LID, [0.004, 0.011, 0.011, 0.003], "hide", (0, 1, 0), section=SQUARE)
    return [Piece(skull, "floor", rigid("head")), Piece(mouth, "floor", rigid("head")), Piece(part.face(FACE, [("inner", SOCKET), ("glow", EYE)]), "floor", rigid("head"), "plate"),
            *pair(Piece(lid, "floor", rigid("head"), "plate")), Piece(sweep(BEAK, [0.018, 0.050, 0.036, 0.003], "beak", (0, 0.4, -1), 0.7, SQUARE), "floor", rigid("head"), "plate")]


def _jaw():
    moss = Form().merge(*(part.tuft((side * across, 0.300, along), (0, -1, 0), (0, -0.7, 0.7), long, wide, "turf") for across, along, long, wide in MOSS for side in {1, -1 if across else 1}))
    return [Piece(part.jaw(JAW), "floor", rigid("jaw"), "plate"), Piece(moss, "floor", rigid("jaw"), "cut")]


# The shell

def _strip(rows, stuffs):
    """Faces between rings of points that go all the way around."""
    form, count = Form(), len(rows[0])
    for (one, two), stuff in zip(zip(rows, rows[1:]), stuffs):
        form.add([*one, *two], [(i, count + i, count + (i + 1) % count, (i + 1) % count) for i in range(count)], stuff)
    return form


def _dome():
    around = np.arange(SIDES) * 360.0 / SIDES + 180.0 / SIDES
    return _strip([shell(around, level) for level in range(6)], ["inner", "inner", "seam", "seam", "seam"])


def _plate(corners, stuff, thick, smaller, mark=None, edges=(0, 1, 2, 3)):
    """A horn plate that lies on the shell, smaller than the field between [corners], with something painted on it.
    Only the [edges] that can be seen are made."""
    corners = np.array(corners)
    middle = corners.mean(0)
    out = unit(middle * (1, 0.9, 1) - (0, 0.10, 0))
    low = corners + (middle - corners) * smaller * 0.4
    flat = unit(np.cross(corners[2] - corners[0], corners[3] - corners[1]))
    level = corners - ((corners - middle) @ flat)[:, None] * flat # or a mark would sink into it
    high = level + (middle - level) * smaller + out * thick
    n = len(corners)
    form = Form().add([*low, *high], [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in edges] + [tuple(range(n, 2 * n))], stuff)
    if np.cross(high[1] - high[0], high[2] - high[1]) @ out < 0:
        form.faces = [face[::-1] for face in form.faces]
    if mark:
        inner = [(high[i] + high[(i + 1) % n]) / 2 for i in range(n)]
        spot = [middle + out * (thick + 0.003) + (point - middle - out * thick) * 0.52 for point in inner]
        face = tuple(range(n))
        form.add(spot, [face if np.cross(spot[1] - spot[0], spot[2] - spot[1]) @ out > 0 else face[::-1]], mark)
    return form


def _plates():
    """A row of large plates, and above it a row of smaller ones that lie between them."""
    form, step = Form(), 360.0 / SIDES
    for i in range(SIDES):
        a, b = (i - 0.5) * step, (i + 0.5) * step
        form.merge(_plate([shell(a, 3.05), shell(b, 3.05), shell(b, 4.0), shell(a, 4.0)], "shell", 0.020, 0.13, "accent" if i % 2 else None))
        form.merge(_plate([shell(a, 4.04), shell(b, 4.04), shell(b, 4.95), shell(a, 4.95)], "horn", 0.016, 0.14, edges=(0, 1, 3)))
    return form


def _meadow():
    """Turf that hangs down over the upper plates."""
    around = np.arange(SIDES) * 360.0 / SIDES
    ragged = 4.62 - 0.34 * np.abs(np.sin(np.arange(SIDES) * 2.4))
    edge = np.array([shell(angle, level) for angle, level in zip(around, ragged)])
    out = unit(edge * (1, 0, 1))
    return _strip([edge + out * 0.012, edge + out * 0.022 + (0, 0.022, 0), shell(around, 5.45) + (0, 0.030, 0), shell(around, 6.2) + (0, 0.010, 0)], ["turf", "turf", "turf"])


# The cottage. Its door looks to the front, its gable is above the door, and it leans a little.

FLOOR, EAVES, RIDGE = 0.470, 0.602, 0.745
FRONT, REAR, WIDE = -0.150, 0.150, 0.118
LEAN = np.radians(3.5)


def _leaning(form):
    turn = np.array([[np.cos(LEAN), np.sin(LEAN), 0], [-np.sin(LEAN), np.cos(LEAN), 0], [0, 0, 1]])
    return Form().merge(form).moved((0, -FLOOR, -0.0)).moved((0, FLOOR, 0.020), turn=turn)


def _without(form, faces):
    """The last faces are left out, because nobody can see them."""
    form.faces, form.stuff = form.faces[:-faces], form.stuff[:-faces]
    return form


def _board(corners, out, thick, stuff):
    """A flat piece on a wall, without a back. [corners] go around it."""
    low, n = np.array(corners, float), len(corners)
    high = low + np.array(out, float) * thick
    return _without(Form().add([*low, *high], [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)] + [tuple(range(n, 2 * n)), tuple(range(n))[::-1]], stuff).outward(), 1)


def _walls():
    gable = [(-WIDE, FLOOR), (WIDE, FLOOR), (WIDE * 1.06, EAVES), (0, RIDGE - 0.012), (-WIDE * 1.06, EAVES)]
    front, back = [(x, y, FRONT) for x, y in gable], [(x, y, REAR) for x, y in gable]
    return Form().add([*front, *back], [tuple(range(5))[::-1], tuple(range(5, 10))] + [(i, (i + 1) % 5, (i + 1) % 5 + 5, i + 5) for i in range(5)], "wall").outward()


def _roof():
    """Two sides that sag in the middle and reach far over the walls."""
    form = Form()
    for side in (1, -1):
        rows = []
        for z, sag in ((FRONT - 0.045, 0.0), (0.0, 0.016), (REAR + 0.040, 0.0)):
            rows.append([(0, RIDGE - sag + 0.018, z), (side * 0.095, (RIDGE + EAVES) / 2 - sag * 0.8 + 0.004, z), (side * 0.182, EAVES - 0.040 - sag * 0.5, z)])
        top = np.array(rows).reshape(-1, 3)
        low = top - (side * 0.006, 0.026, 0)
        faces, n = [], len(top)
        for row in range(2):
            for i in range(2):
                a = row * 3 + i
                faces += [(a, a + 3, a + 4, a + 1), (n + a, n + a + 1, n + a + 4, n + a + 3)]
        faces += [(i, i + 1, n + i + 1, n + i) for i in (0, 1)] + [(6 + i, n + 6 + i, n + 7 + i, 7 + i) for i in (0, 1)] + [(2, 5, n + 5, n + 2), (5, 8, n + 8, n + 5)]
        slab = Form().add([*top, *low], faces, (["accent", "wood"] * 4) + ["wood"] * 6)
        if side < 0:
            slab.faces = [face[::-1] for face in slab.faces]
        form.merge(slab)
    return form


def _shingles():
    """The shadows under the rows of shingles."""
    form, inward = Form(), 0.004
    for side in (1, -1):
        for share in (0.30, 0.62, 0.94):
            line = []
            for z, sag in ((FRONT - 0.046, 0.0), (0.0, 0.016), (REAR + 0.041, 0.0)):
                slope = np.array([(0, RIDGE - sag + 0.018, z), (side * 0.095, (RIDGE + EAVES) / 2 - sag * 0.8 + 0.004, z), (side * 0.182, EAVES - 0.040 - sag * 0.5, z)])
                out = np.array((side * 0.75, 0.66, 0)) * inward
                line.append([np.array([np.interp(at * 2, range(3), slope[:, axis]) for axis in range(3)]) + out for at in (share, share + 0.055)])
            points = np.array(line).reshape(-1, 3)
            form.add(points, [face[::side] for face in ((0, 2, 3, 1), (2, 4, 5, 3))], "lining")
    return form


def _timber():
    form = Form()
    def beam(x0, y0, x1, y1, z, out, wide=0.012):
        way = unit(np.array((x1 - x0, y1 - y0, 0.0)))
        across = np.array((-way[1], way[0], 0)) * wide
        a, b = np.array((x0, y0, z)), np.array((x1, y1, z))
        form.merge(Form().add([a - across + out, b - across + out, b + across + out, a + across + out], [(0, 1, 2, 3) if (np.cross(b - a, across) @ out) > 0 else (3, 2, 1, 0)], "wood"))
    for z, out in ((FRONT, np.array((0, 0, -0.005))), (REAR, np.array((0, 0, 0.005)))):
        beam(-WIDE, EAVES, WIDE, EAVES, z, out)
        beam(-WIDE + 0.010, FLOOR, -WIDE + 0.006, EAVES, z, out)
        beam(WIDE - 0.010, FLOOR, WIDE - 0.006, EAVES, z, out)
    return form


def _openings():
    door = [(-0.034, FLOOR, FRONT), (0.034, FLOOR, FRONT), (0.034, 0.550, FRONT), (0.0, 0.574, FRONT), (-0.034, 0.550, FRONT)]
    form = _board(door, (0, 0, -1), 0.010, "wood")
    form.merge(_pane([(0, 0.672, FRONT), (0.026, 0.646, FRONT), (0, 0.620, FRONT), (-0.026, 0.646, FRONT)], (0, 0, -1)))
    for side in (1, -1):
        x = side * (WIDE * 1.045)
        for z in (-0.070, 0.060):
            form.merge(_pane([(x, 0.578, z - 0.030), (x, 0.578, z + 0.030), (x - side * 0.002, 0.516, z + 0.030), (x - side * 0.002, 0.516, z - 0.030)], (side, 0, 0)))
    form.merge(_pane([(-0.034, 0.582, REAR), (0.034, 0.582, REAR), (0.034, 0.520, REAR), (-0.034, 0.520, REAR)], (0, 0, 1)))
    return form


def _pane(corners, out):
    """A lit window in its frame."""
    corners, out = np.array(corners, float), np.array(out, float)
    middle = corners.mean(0)
    frame = _board(middle + (corners - middle) * 1.28, out, 0.008, "wood")
    glass = corners + out * 0.011
    face = (0, 1, 2, 3) if np.cross(glass[1] - glass[0], glass[2] - glass[1]) @ out > 0 else (3, 2, 1, 0)
    return frame.add(glass, [face], "glow")


def _post(low, high, wide, stuff, wider=1.0):
    low, high = np.array(low, float), np.array(high, float)
    ring = np.array([(-1, 0, -1), (1, 0, -1), (1, 0, 1), (-1, 0, 1)]) * wide
    faces = [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)] + [(4, 5, 6, 7), (3, 2, 1, 0)]
    return _without(Form().add([*(low + ring), *(high + ring * wider)], faces, stuff).outward(), 1)


def _chimney():
    return _post((0.066, 0.640, 0.070), (0.068, 0.785, 0.070), 0.026, "stone").merge(_post((0.068, 0.776, 0.070), (0.068, 0.800, 0.070), 0.034, "stone"))


def _fence():
    form, posts = Form(), []
    for angle in (52, 80, 108, 136, 164, 196, 224, 252, 280, 308):
        at = shell(angle, 5.30) + (0, 0.020, 0)
        posts.append(at)
        form.merge(_post(at, at + (0, 0.062, 0), 0.008, "wood", 0.8))
    for one, two in zip(posts, posts[1:]):
        form.add([one + (0, 0.036, 0), two + (0, 0.036, 0), two + (0, 0.050, 0), one + (0, 0.050, 0)], [(0, 1, 2, 3), (3, 2, 1, 0)], "wood")
    return form


def _crook():
    """The pole that the lantern hangs from."""
    path = [(0.075, 0.470, -0.215), (0.070, 0.580, -0.245), (0.050, 0.655, -0.310), (0.018, 0.672, -0.385), (0.0, 0.645, -0.425)]
    return sweep(path, [0.012, 0.012, 0.011, 0.009, 0.006], "wood", (1, 0, 0), section=[(1, -0.6), (0, 1), (-1, -0.6)])


def _lantern():
    at = np.array((0.0, 0.0, -0.420))
    ring = np.array([(-1, 0, 0), (0, 0, -1), (1, 0, 0), (0, 0, 1)])
    rows = [at + (0, y, 0) + ring * wide for y, wide in ((0.636, 0.006), (0.614, 0.036), (0.606, 0.026), (0.560, 0.032), (0.548, 0.020))]
    form = Form()
    for (one, two), stuff in zip(zip(rows, rows[1:]), ("metal", "metal", "glow", "metal")):
        form.add([*one, *two], [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)], stuff)
    form.add(rows[-1], [(0, 1, 2, 3)], "metal")
    for i, face in enumerate(form.faces):
        points = form.points[list(face)]
        out = points.mean(0) - (at + (0, 0.590, 0))
        if np.cross(points[1] - points[0], points[2] - points[1]) @ out < 0:
            form.faces[i] = face[::-1]
    return form


def _house():
    cottage = _leaning(Form().merge(_walls(), _roof(), _shingles(), _timber(), _openings(), _chimney()))
    return [Piece(cottage, "floor", HOUSE, "cut"), Piece(_fence(), "floor", HOUSE, "cut"), Piece(_crook(), "floor", HOUSE, "cut"), Piece(_lantern(), "floor", rigid("lamp"), "cut")]


def pieces():
    tail = sweep(TAIL, [0.05, 0.036, 0.024, 0.004], "hide", (0, 1, 0.01), section=SQUARE)
    return [part.skin(TRUNK, [HIND_LEG, FORE_LEG]), *part.claws(FORE_LEG, "fingers_r", 0.050, 0.022), *part.claws(HIND_LEG, "toes_r", 0.044, 0.020), *_head(), *_jaw(),
            Piece(tail, "floor", along("hips", ("tail_root", 0.380, 0.03), axis=2)), Piece(_dome(), "floor", HOUSE, "cut"), Piece(_plates(), "floor", HOUSE, "cut"), Piece(_meadow(), "floor", HOUSE, "cut"), *_house()]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("5f6a48"), cloth=rgb("6a6478"), under=rgb("3a3644"), metal=rgb("a59a8c"), trim=rgb("c9a25a"),
                    hide=rgb("8c8474"), dark=rgb("665c54"), inner=rgb("1d1a20"), seam=rgb("4a3a3c"), shell=rgb("8a6858"), horn=rgb("9c7a62"), beak=rgb("9c8c70"), turf=rgb("7c8658"),
                    wall=rgb("eadfc8"), wood=rgb("70503e"), stone=rgb("9b95a0"), **TINTED),
    pieces=pieces,
)
