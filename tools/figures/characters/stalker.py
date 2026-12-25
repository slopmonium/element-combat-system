"""The Stalker: a long, lean cat on high legs, with a small head, sabre teeth and shoulder blades that stand
up when it prowls. It has no mane. Its stripes, its eyes and the tip of its tail have the emblem's colour."""
import numpy as np

from characters import beast_parts as part
from characters.stalker_shape import FORE_LEG, HIND_LEG, TRUNK
from kit.body.beast import Beast
from kit.body.skin import along, rigid
from kit.character import Character
from kit.shapes.form import Form, sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

SIZE = 2.12 ## how many times its measures it is tall: its shoulders are a metre and a half above the ground
DIAMOND = [(1, 0), (0, 1), (-1, 0), (0, -1)]

## The head is modelled looking straight ahead with its joint at the first place, and worn at the second.
MODELLED, WORN, LARGER, BOWED = (0, 0.66, -0.39), (0, 0.594, -0.465), 1.12, np.radians(10)


def _worn(place):
    x, y, z = np.subtract(place, MODELLED) * LARGER
    return tuple(float(each) for each in np.add(WORN, (x, y * np.cos(BOWED) + z * np.sin(BOWED), z * np.cos(BOWED) - y * np.sin(BOWED))))


EAR = [(0.074, 0.768, -0.402), (0.100, 0.806, -0.372), (0.120, 0.842, -0.332)]
TAIL = [(0, 0.590, 0.375), (0, 0.586, 0.470), (0, 0.520, 0.575), (0, 0.415, 0.655), (0, 0.330, 0.750), (0, 0.300, 0.860), (0, 0.330, 0.965), (0, 0.390, 1.035)]
BODY = Beast(size=SIZE, joints={
    "hips": ("", (0, 0.588, 0.310), (0, 0.586, 0.110)), "waist": ("hips", (0, 0.586, 0.110), (0, 0.584, -0.060)), "torso": ("waist", (0, 0.584, -0.060), (0, 0.585, -0.345)),
    "neck": ("torso", (0, 0.585, -0.345), WORN), "head": ("neck", WORN, _worn((0, 0.650, -0.600))),
    "shoulder_r": ("torso", (0.050, 0.665, -0.190), (0.096, 0.505, -0.255)), "arm_r": ("shoulder_r", (0.096, 0.505, -0.255), (0.112, 0.360, -0.178)),
    "fore_r": ("arm_r", (0.112, 0.360, -0.178), (0.104, 0.128, -0.224)), "hand_r": ("fore_r", (0.104, 0.128, -0.224), (0.108, 0.040, -0.278)),
    "fingers_r": ("hand_r", (0.108, 0.040, -0.278), (0.108, 0.022, -0.356)),
    "leg_r": ("hips", (0.080, 0.555, 0.288), (0.104, 0.350, 0.192)), "shin_r": ("leg_r", (0.104, 0.350, 0.192), (0.090, 0.192, 0.374)),
    "foot_r": ("shin_r", (0.090, 0.192, 0.374), (0.093, 0.036, 0.300)), "toes_r": ("foot_r", (0.093, 0.036, 0.300), (0.093, 0.022, 0.220)),
    "jaw": ("head", _worn((0, 0.655, -0.450)), _worn((0, 0.596, -0.590))), "ear_r": ("head", _worn(EAR[0]), _worn(EAR[2])),
    "tail_root": ("hips", TAIL[0], TAIL[2]), "tail_middle": ("tail_root", TAIL[2], TAIL[4]), "tail_tip": ("tail_middle", TAIL[4], TAIL[7]),
})

## From the brow to the nose, see beast_parts. Broad between the cheeks and short in front.
FACE = [(0.375, 0.784, 0.074, 0.110), (0.420, 0.800, 0.106, 0.158), (0.482, 0.784, 0.110, 0.154), (0.522, 0.738, 0.066, 0.088), (0.576, 0.716, 0.054, 0.070), (0.608, 0.690, 0.036, 0.046)]
SOCKET = [(0.33, 2.97), (0.50, 1.98), (0.76, 1.80), (0.73, 2.50)]
EYE = [(0.39, 2.86), (0.53, 2.22), (0.71, 1.98), (0.68, 2.42)]
MARKS = [[(0.05, 0.10), (0.16, 0.45), (0.10, 1.55)], [(0.30, 0.20), (0.44, 0.55), (0.36, 1.35)]] ## stripes from the brow back
BROW = [(0.016, 0.728, -0.534), (0.052, 0.752, -0.506), (0.082, 0.758, -0.478), (0.094, 0.744, -0.446)]
JAW = [(0.385, 0.662, 0.072, 0.074), (0.440, 0.648, 0.080, 0.056), (0.510, 0.622, 0.062, 0.046), (0.560, 0.606, 0.048, 0.040), (0.592, 0.602, 0.030, 0.028)]
## Fur at the cheeks: place, out of the skin, back along it, length and width.
CHEEKS = [((0.092, 0.690, -0.420), (1, -0.2, 0), (0.10, -0.55, 1), 0.088, 0.036, "hair"), ((0.084, 0.650, -0.425), (0.8, -0.6, 0), (0.05, -0.75, 0.9), 0.082, 0.034, "accent")]
RINGS = [(3.10, 3.55), (4.15, 4.60), (5.10, 5.55)] ## around the tail, counted by its places
## See _stripe: place along at the spine and at the end, degrees where it begins and ends, and its width.
STRIPES = [
    (-0.330, -0.290, 8, 100, 0.046), (-0.110, -0.070, 6, 132, 0.058), (-0.022, 0.022, 10, 134, 0.052),
    (0.062, 0.106, 6, 130, 0.050), (0.144, 0.190, 10, 120, 0.050), (0.222, 0.282, 6, 84, 0.052), (0.302, 0.350, 10, 76, 0.044),
]


def _on_skin(place, degrees):
    """A place on the flat faces of the trunk, and which way is out."""
    def ring(turn):
        height, wide, up, down = (np.interp(-place, [-each[0] for each in TRUNK.rings], [each[i] for each in TRUNK.rings]) for i in range(1, 5))
        rise = np.cos(np.radians(turn))
        return np.array((np.sin(np.radians(turn)) * wide, height + rise * (up if rise > 0 else down), place))
    step = 360.0 / part.ROUND
    before = np.floor(degrees / step) * step
    one, two = ring(before), ring(before + step)
    way = two - one
    out = np.array((way[1], -way[0], 0.0))
    out = out / np.linalg.norm(out)
    return one + way * (degrees - before) / step, out if out @ (one - (0, one[1], one[2]) + (0, np.cos(np.radians(degrees)), 0)) > 0 else -out


def _stripe(begin, end, first, last, wide):
    """A dart that runs down the side from the spine, on the right and on the left."""
    turns = sorted({first, last, *(turn for turn in (45, 90) if first + 4 < turn < last - 4)})
    form, rows = Form(), []
    for turn in turns:
        share = (turn - first) / (last - first)
        middle, half = begin + (end - begin) * share, wide * 0.5 * (1 - share) ** 0.6 if share else wide * 0.32
        rows.append([_on_skin(middle + side * half, turn) for side in (-1, 1)])
    rows[1:-1] = [[(place, out) for place, out in row] for row in rows[1:-1]]
    points = [place + out * 0.007 for row in rows for place, out in row]
    faces = [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(len(rows) - 1)]
    out = rows[0][0][1]
    a, b, c = (points[i] for i in faces[0][:3])
    if np.cross(b - a, c - a) @ out < 0:
        faces = [face[::-1] for face in faces]
    form.add(points, faces, "accent")
    return form.merge(form.mirrored())


def _head():
    throat = sweep([(0, 0.665, -0.320), (0, 0.690, -0.370), (0, 0.696, -0.440), (0, 0.666, -0.520), (0, 0.650, -0.596)], [0.06, 0.082, 0.078, 0.044, 0.034], "inner", (0, 1, 0), 0.9, part.FIVE)
    skull = sweep([(0, 0.650, -0.300), (0, 0.672, -0.335), (0, 0.692, -0.380), (0, 0.696, -0.425), (0, 0.698, -0.445)], [0.056, 0.088, 0.104, 0.101, 0.07], "hide", (0, 1, 0.2), 0.96)
    sabre = sweep([(0.038, 0.668, -0.578), (0.041, 0.630, -0.592), (0.040, 0.580, -0.592), (0.037, 0.532, -0.572)], [0.013, 0.015, 0.011, 0.002], "metal", (1, 0, 0), section=DIAMOND)
    upper = part.teeth([((0.052, 0.646, -0.535), 0.026, 0.011), ((0.012, 0.646, -0.606), 0.022, 0.009)], -1)
    return [Piece(throat, "floor", rigid("head")), Piece(skull, "floor", rigid("head")),
            Piece(part.face(FACE, [("inner", SOCKET), ("glow", EYE), *(("accent", mark) for mark in MARKS)]), "floor", rigid("head"), "plate"),
            *pair(Piece(sweep(BROW, [0.006, 0.014, 0.013, 0.004], "hide", (0, 1, 0), section=DIAMOND), "floor", rigid("head"), "plate")),
            Piece(part.nose((0, 0.692, -0.610), 0.024, 0.020, 0.024), "floor", rigid("head"), "cut"), *pair(Piece(sabre, "floor", rigid("head"), "plate")), Piece(upper, "floor", rigid("head"), "cut")]


def _jaw():
    lower = part.teeth([((0.052, 0.612, -0.535), 0.026, 0.011), ((0.018, 0.602, -0.588), 0.026, 0.009)], 1)
    tongue = sweep([(0, 0.642, -0.470), (0, 0.630, -0.515), (0, 0.616, -0.560), (0, 0.612, -0.580)], [0.024, 0.034, 0.030, 0.012], "tongue", (0, 1, 0), 0.30, DIAMOND)
    return [Piece(tongue, "floor", rigid("jaw")), Piece(part.jaw(JAW), "floor", rigid("jaw"), "plate"), Piece(lower, "floor", rigid("jaw"), "cut")]


def _worn_head():
    cheeks = Form().merge(*(part.tuft(at, out, back, long, wide, tip) for at, out, back, long, wide, tip in CHEEKS))
    pieces = [*_head(), *_jaw(), *pair(Piece(cheeks, "floor", rigid("head"), "cut")), *pair(Piece(part.ear(*EAR, 0.044), "floor", rigid("ear_r"), "cut"))]
    for piece in pieces:
        piece.form.points = [np.array(_worn(point)) for point in piece.form.points]
    return pieces


def _blades():
    """The shoulder blades, the highest part of a prowling cat."""
    blade = sweep([(0.048, 0.628, -0.095), (0.052, 0.672, -0.150), (0.056, 0.694, -0.210), (0.072, 0.660, -0.275), (0.096, 0.570, -0.315)], [0.006, 0.026, 0.036, 0.038, 0.016], "hide", (1, 0.4, 0), 0.72, part.FIVE)
    return pair(Piece(blade, "floor", rigid("shoulder_r"), "cut"))


def _along_tail(share):
    return tuple(float(np.interp(share, range(len(TAIL)), [place[axis] for place in TAIL])) for axis in range(3))


def _tail():
    follow = along("hips", ("tail_root", 0.400, 0.02), ("tail_middle", TAIL[2][2], 0.04), ("tail_tip", TAIL[4][2], 0.04), axis=2)
    sizes = [0.052, 0.045, 0.036, 0.031, 0.031, 0.034, 0.033, 0.010]
    tail = sweep(TAIL, sizes, "hide", (0, 1, 0.01), section=part.FIVE)
    end = Form()
    for first, last in RINGS:
        line, wide = [_along_tail(share) for share in (first, (first + last) / 2, last)], [float(np.interp(share, range(len(sizes)), sizes)) + 0.005 for share in (first, (first + last) / 2, last)]
        end.merge(sweep(line, wide, "accent", (0, 1, 0.01), section=part.FIVE))
    tip = sweep([_along_tail(6.0), _along_tail(6.5), TAIL[7]], [0.038, 0.027, 0.004], "accent", (0, 1, 0.01), section=part.FIVE)
    end.merge(tip)
    return [Piece(tail, "floor", follow), Piece(end, "floor", follow, "cut")]


def pieces():
    spine = along("hips", *((joint, begins, -reach) for joint, begins, reach in TRUNK.bends[::-1]), axis=2)
    return [part.skin(TRUNK, [HIND_LEG, FORE_LEG]), Piece(Form().merge(*(_stripe(*stripe) for stripe in STRIPES)), "floor", spine), *_blades(),
            *part.claws(FORE_LEG, "fingers_r", 0.070, 0.015), *part.claws(HIND_LEG, "toes_r", 0.048, 0.013), *_worn_head(), *_tail()]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("2b2636"), cloth=rgb("6a6478"), under=rgb("3a3644"), metal=rgb("e0d8c8"), trim=rgb("c9a25a"),
                    hide=rgb("6f677c"), dark=rgb("443c50"), inner=rgb("1a1720"), tongue=rgb("6b3440"), **TINTED),
    pieces=pieces,
)
