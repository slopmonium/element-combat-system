"""The Homestead: an ancient tortoise with a bit of meadow on its shell, out of which a large crystal
has grown. The crystal and what is painted on the shell have the emblem's colour."""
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

SIZE = 4.0 ## how many times its measures it is tall: its crystal ends 3.2 metres above the ground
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
})
CARRIED = rigid("waist") ## moves the shell and all that grows on it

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
    top = shell(around, 6.2) + (0, 0.010, 0)
    turf = _strip([edge + out * 0.012, edge + out * 0.022 + (0, 0.022, 0), shell(around, 5.45) + (0, 0.030, 0), top], ["turf"] * 3)
    return turf.add(top, [tuple(range(SIDES))[::-1]], "turf")


# The crystal

## The game tints these. The emblem's colour is a pale one, and turns brown where it only gets darker, so
## they keep less of its green than of the rest.
CRYSTAL = {"crystal": (0.84, 0.46, 0.67), "facet": (0.67, 0.34, 0.53), "gleam": (1.0, 0.64, 0.84)}
## The large one and the shards at its foot: the middle of its foot, where its tip is, how thick, and how far it is turned.
CRYSTALS = [
    ((0.005, 0.455, 0.010), (0.045, 0.815, 0.055), 0.098, 12), ((-0.120, 0.450, -0.045), (-0.205, 0.625, -0.085), 0.046, 40), ((0.115, 0.450, -0.085), (0.165, 0.590, -0.150), 0.040, 5),
    ((0.130, 0.445, 0.090), (0.225, 0.640, 0.140), 0.048, 25), ((-0.075, 0.450, 0.140), (-0.115, 0.605, 0.225), 0.042, 50), ((-0.020, 0.455, -0.135), (-0.035, 0.560, -0.200), 0.034, 20),
]
## Around a crystal: how far out each of its edges is, how high the edge ends as a share of the length, and what the side after it is made of.
EDGES = [(1.00, 0.70, "crystal"), (0.86, 0.62, "gleam"), (1.04, 0.74, "crystal"), (0.92, 0.66, "crystal"), (1.00, 0.60, "facet"), (0.88, 0.72, "crystal")]


def _crystal(foot, tip, thick, turned):
    """Six sides that widen a little and end in a crooked point. The sides differ in how dark they are, so
    that it looks cut from any side."""
    foot, tip = np.array(foot, float), np.array(tip, float)
    way = tip - foot
    one = unit(np.cross(way, (0, 0, 1)))
    other, n = unit(np.cross(one, way)), len(EDGES)
    turns = np.radians(np.arange(n) * 360.0 / n + turned)
    spokes = [(one * np.cos(turn) + other * np.sin(turn)) * thick * out for turn, (out, _high, _stuff) in zip(turns, EDGES)]
    low = [foot + spoke * 0.80 for spoke in spokes]
    high = [foot + way * edge[1] + spoke for spoke, edge in zip(spokes, EDGES)]
    kinds = [stuff for _out, _high, stuff in EDGES]
    sides = [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    tops = [(i + n, (i + 1) % n + n, 2 * n) for i in range(n)]
    return Form().add([*low, *high, tip], sides + tops, kinds + kinds[2:] + kinds[:2]).outward()


def pieces():
    tail = sweep(TAIL, [0.05, 0.036, 0.024, 0.004], "hide", (0, 1, 0.01), section=SQUARE)
    return [part.skin(TRUNK, [HIND_LEG, FORE_LEG]), *part.claws(FORE_LEG, "fingers_r", 0.050, 0.022), *part.claws(HIND_LEG, "toes_r", 0.044, 0.020), *_head(), *_jaw(),
            Piece(tail, "floor", along("hips", ("tail_root", 0.380, 0.03), axis=2)), Piece(_dome(), "floor", CARRIED, "cut"), Piece(_plates(), "floor", CARRIED, "cut"), Piece(_meadow(), "floor", CARRIED, "cut"), Piece(Form().merge(*(_crystal(*each) for each in CRYSTALS)), "floor", CARRIED, "cut")]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("5f6a48"), cloth=rgb("6a6478"), under=rgb("3a3644"), metal=rgb("a59a8c"), trim=rgb("c9a25a"),
                    hide=rgb("8c8474"), dark=rgb("665c54"), inner=rgb("1d1a20"), seam=rgb("4a3a3c"), shell=rgb("8a6858"), horn=rgb("9c7a62"), beak=rgb("9c8c70"), turf=rgb("7c8658"),
                    **CRYSTAL, **TINTED),
    pieces=pieces,
)
