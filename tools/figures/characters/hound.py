"""The Hound: a small, hunched beast with a long muzzle full of teeth, heavy shoulders and long claws. The tips of
its mane and its eyes have the emblem's colour, so that everyone sees whose side it was set loose for."""
import numpy as np

from characters import beast_parts as part
from characters.hound_shape import FORE_LEG, HIND_LEG, TRUNK, back, longer
from kit.body.beast import HOUND, Beast
from kit.body.skin import along, rigid
from kit.character import Character
from kit.shapes.form import sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

## The head is modelled looking straight ahead with its joint at the first place, and worn at the second.
MODELLED, WORN, LARGER, BOWED = (0, 0.66, -0.39), (0, 0.560, -0.405), 1.22, np.radians(9)


def _worn(place):
    x, y, z = np.subtract(place, MODELLED) * LARGER
    turned = (x, y * np.cos(BOWED) + z * np.sin(BOWED), z * np.cos(BOWED) - y * np.sin(BOWED))
    return tuple(float(each) for each in np.add(WORN, turned))


EAR = [(0.062, 0.782, -0.400), (0.098, 0.845, -0.330), (0.135, 0.880, -0.225)]
TAIL = [longer(place) for place in [(0, 0.478, 0.245), (0, 0.470, 0.330), (0, 0.415, 0.420), (0, 0.355, 0.490), (0, 0.335, 0.570), (0, 0.350, 0.630)]]
JOINTS = {name: (parent, longer(at), longer(to)) for name, (parent, at, to) in HOUND.items()}
BODY = Beast(joints=JOINTS | {
    "neck": ("torso", HOUND["neck"][1], WORN), "head": ("neck", WORN, _worn((0, 0.640, -0.690))),
    "jaw": ("head", _worn((0, 0.645, -0.455)), _worn((0, 0.580, -0.680))),
    "ear_r": ("head", _worn(EAR[0]), _worn(EAR[2])),
    "tail_root": ("hips", TAIL[0], TAIL[2]), "tail_middle": ("tail_root", TAIL[2], TAIL[4]), "tail_tip": ("tail_middle", TAIL[4], longer((0, 0.375, 0.700))),
})

## From the brow to the nose, see beast_parts.
FACE = [(0.385, 0.800, 0.074, 0.100), (0.425, 0.806, 0.106, 0.150), (0.492, 0.780, 0.110, 0.150), (0.538, 0.712, 0.058, 0.080), (0.670, 0.690, 0.044, 0.064), (0.706, 0.668, 0.028, 0.044)]
SOCKET = [(0.35, 2.97), (0.50, 2.03), (0.715, 2.03), (0.715, 2.50)]
EYE = [(0.40, 2.88), (0.52, 2.26), (0.68, 2.16), (0.68, 2.44)]
BROW = [(0.020, 0.724, -0.548), (0.054, 0.748, -0.517), (0.087, 0.754, -0.490), (0.110, 0.740, -0.450)] ## heavy, and lowest between the eyes
JAW = [(0.385, 0.668, 0.066, 0.076), (0.445, 0.655, 0.076, 0.058), (0.530, 0.622, 0.058, 0.048), (0.610, 0.598, 0.044, 0.040), (0.680, 0.588, 0.028, 0.030)]
## See beast_parts.mane, before back(). It is longest over the shoulders.
MANE = [
    (-0.390, 26, 0.130, 0.050, "accent"), (-0.385, 74, 0.125, 0.052, "accent"), (-0.375, 122, 0.120, 0.052, "accent"),
    (-0.335, 0, 0.175, 0.058, "accent"), (-0.330, 50, 0.165, 0.060, "accent"), (-0.320, 98, 0.150, 0.060, "accent"),
    (-0.265, 25, 0.200, 0.064, "accent"), (-0.250, 74, 0.165, 0.062, "accent"), (-0.200, 0, 0.215, 0.066, "accent"), (-0.180, 46, 0.170, 0.060, "accent"),
    (-0.115, 20, 0.170, 0.056, "accent"), (-0.098, 0, 0.175, 0.056, "hair"), (-0.080, 22, 0.150, 0.052, "hair"),
    (-0.066, 0, 0.160, 0.052, "hair"), (-0.046, 0, 0.145, 0.048, "hair"), (-0.024, 0, 0.130, 0.044, "hair"), (0.000, 0, 0.112, 0.040, "hair"), (0.045, 0, 0.095, 0.036, "hair"),
]


def _head():
    throat = sweep([(0, 0.665, -0.300), (0, 0.690, -0.360), (0, 0.698, -0.440), (0, 0.664, -0.530), (0, 0.646, -0.694)], [0.06, 0.080, 0.076, 0.036, 0.030], "inner", (0, 1, 0), 0.9, part.FIVE)
    skull = sweep([(0, 0.655, -0.320), (0, 0.690, -0.350), (0, 0.700, -0.392), (0, 0.698, -0.430), (0, 0.698, -0.450)], [0.078, 0.102, 0.108, 0.101, 0.07], "hide", (0, 1, 0.2), 1.0)
    upper = part.teeth([((0.048, 0.642, -0.555), 0.030, 0.012), ((0.041, 0.636, -0.605), 0.040, 0.013), ((0.028, 0.634, -0.688), 0.068, 0.015), ((0.010, 0.634, -0.704), 0.026, 0.009)], -1)
    return [Piece(throat, "floor", rigid("head")), Piece(skull, "floor", rigid("head")),
            Piece(part.face(FACE, [("inner", SOCKET), ("glow", EYE)]), "floor", rigid("head"), "plate"),
            *pair(Piece(sweep(BROW, [0.008, 0.017, 0.015, 0.004], "hide", (0, 1, 0), section=[(1, 0), (0, 1), (-1, 0), (0, -1)]), "floor", rigid("head"), "plate")),
            Piece(part.nose((0, 0.672, -0.708), 0.022, 0.026, 0.026), "floor", rigid("head"), "cut"), Piece(upper, "floor", rigid("head"), "cut")]


def _jaw():
    lower = part.teeth([((0.046, 0.606, -0.585), 0.034, 0.011), ((0.036, 0.592, -0.655), 0.058, 0.014), ((0.012, 0.586, -0.677), 0.026, 0.009)], 1)
    tongue = sweep([(0, 0.645, -0.480), (0, 0.632, -0.540), (0, 0.612, -0.610), (0, 0.606, -0.655)], [0.022, 0.034, 0.030, 0.012], "tongue", (0, 1, 0), 0.30, [(1, 0), (0, 1), (-1, 0), (0, -1)])
    return [Piece(tongue, "floor", rigid("jaw")), Piece(part.jaw(JAW), "floor", rigid("jaw"), "plate"), Piece(lower, "floor", rigid("jaw"), "cut")]


def _worn_head():
    pieces = [*_head(), *_jaw(), *pair(Piece(part.ear(*EAR, 0.036), "floor", rigid("ear_r"), "cut"))]
    for piece in pieces:
        piece.form.points = [np.array(_worn(point)) for point in piece.form.points]
    return pieces


def _tail():
    follow = along("hips", ("tail_root", back(0.255), 0.02), ("tail_middle", TAIL[2][2], 0.035), ("tail_tip", TAIL[4][2], 0.03), axis=2)
    end = part.tuft(TAIL[5], (0, 0.3, 1), (0, 0.5, 1), 0.110, 0.042, "accent")
    for at, out, long in ((TAIL[4], (0, 1, 0.1), 0.10), (TAIL[4], (0.8, -0.3, 0.2), 0.10), (TAIL[4], (-0.8, -0.3, 0.2), 0.10), (TAIL[3], (0, 1, 0), 0.09), (TAIL[3], (0, -1, 0), 0.09)):
        end.merge(part.tuft(at, out, (0, -0.15, 1), long * 1.3, 0.038, "hair"))
    return [Piece(sweep(TAIL, [0.026, 0.036, 0.029, 0.024, 0.024, 0.016], "hide", (0, 1, 0.01), section=part.FIVE), "floor", follow), Piece(end, "floor", follow, "cut")]


def pieces():
    spine = along("hips", ("waist", back(0.03), -0.05), ("torso", back(-0.085), -0.05), ("neck", -0.315, -0.03), axis=2)
    return [part.skin(TRUNK, [HIND_LEG, FORE_LEG]), *part.claws(FORE_LEG, "fingers_r", 0.090), *part.claws(HIND_LEG, "toes_r", 0.060), *_worn_head(), Piece(part.mane(TRUNK, [(back(along), *lock) for along, *lock in MANE]), "floor", spine, "cut"), *_tail()]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("332c3e"), cloth=rgb("6a6478"), under=rgb("3a3644"), metal=rgb("cfc8bc"), trim=rgb("c9a25a"),
                    hide=rgb("6a6276"), dark=rgb("423a4e"), inner=rgb("1d1a24"), tongue=rgb("6b3440"), **TINTED),
    pieces=pieces,
)
