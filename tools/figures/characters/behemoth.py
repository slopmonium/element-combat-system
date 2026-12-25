"""The Behemoth: a hunched mountain of a beast that walks on huge forelegs, with a low head, tusks and a
shaggy hump. Its eyes and the tips of its fur have the emblem's colour, as a Hound's do."""
import numpy as np

from characters import beast_parts as part
from characters.behemoth_shape import FORE_LEG, HIND_LEG, TRUNK
from kit.body.beast import Beast
from kit.body.skin import along, rigid
from kit.character import Character
from kit.shapes.form import Form, sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

SIZE = 3.5 ## how many times its measures it is tall: its hump is two and a half metres above the ground
DIAMOND = [(1, 0), (0, 1), (-1, 0), (0, -1)]

## The head is modelled looking straight ahead with its joint at the first place, and worn at the second.
MODELLED, WORN, LARGER, BOWED = (0, 0.66, -0.39), (0, 0.462, -0.450), 1.12, np.radians(17)


def _worn(place):
    x, y, z = np.subtract(place, MODELLED) * LARGER
    return tuple(float(each) for each in np.add(WORN, (x, y * np.cos(BOWED) + z * np.sin(BOWED), z * np.cos(BOWED) - y * np.sin(BOWED))))


EAR = [(0.112, 0.735, -0.385), (0.160, 0.752, -0.320), (0.196, 0.742, -0.240)]
TAIL = [(0, 0.395, 0.290), (0, 0.375, 0.345), (0, 0.325, 0.385), (0, 0.265, 0.400)]
BODY = Beast(size=SIZE, joints={
    "hips": ("", (0, 0.400, 0.190), (0, 0.415, 0.060)), "waist": ("hips", (0, 0.415, 0.060), (0, 0.450, -0.080)), "torso": ("waist", (0, 0.450, -0.080), (0, 0.490, -0.360)),
    "neck": ("torso", (0, 0.490, -0.360), WORN), "head": ("neck", WORN, _worn((0, 0.640, -0.690))),
    "shoulder_r": ("torso", (0.090, 0.610, -0.200), (0.210, 0.490, -0.250)), "arm_r": ("shoulder_r", (0.210, 0.490, -0.250), (0.260, 0.318, -0.172)),
    "fore_r": ("arm_r", (0.260, 0.318, -0.172), (0.250, 0.120, -0.235)), "hand_r": ("fore_r", (0.250, 0.120, -0.235), (0.254, 0.045, -0.275)),
    "fingers_r": ("hand_r", (0.254, 0.045, -0.275), (0.256, 0.025, -0.400)),
    "leg_r": ("hips", (0.115, 0.375, 0.175), (0.160, 0.248, 0.082)), "shin_r": ("leg_r", (0.160, 0.248, 0.082), (0.144, 0.128, 0.228)),
    "foot_r": ("shin_r", (0.144, 0.128, 0.228), (0.148, 0.035, 0.180)), "toes_r": ("foot_r", (0.148, 0.035, 0.180), (0.148, 0.022, 0.080)),
    "jaw": ("head", _worn((0, 0.650, -0.440)), _worn((0, 0.575, -0.690))), "ear_r": ("head", _worn(EAR[0]), _worn(EAR[2])),
    "tail_root": ("hips", TAIL[0], TAIL[2]), "tail_tip": ("tail_root", TAIL[2], (0, 0.200, 0.405)),
})

## From the brow to the nose, see beast_parts.
FACE = [(0.375, 0.768, 0.114, 0.120), (0.430, 0.778, 0.146, 0.158), (0.492, 0.752, 0.140, 0.148), (0.532, 0.700, 0.092, 0.090), (0.640, 0.684, 0.080, 0.076), (0.700, 0.654, 0.062, 0.050)]
SOCKET = [(0.35, 2.96), (0.50, 2.06), (0.76, 1.96), (0.72, 2.46)]
EYE = [(0.40, 2.86), (0.52, 2.44), (0.69, 2.22), (0.67, 2.44)]
BROW = [(0.004, 0.698, -0.556), (0.052, 0.728, -0.532), (0.106, 0.744, -0.500), (0.136, 0.728, -0.440)]
JAW = [(0.385, 0.650, 0.108, 0.100), (0.450, 0.634, 0.122, 0.092), (0.540, 0.602, 0.112, 0.082), (0.640, 0.590, 0.098, 0.072), (0.722, 0.590, 0.070, 0.050)]
TUSK = [(0.078, 0.575, -0.640), (0.104, 0.612, -0.672), (0.132, 0.660, -0.698), (0.146, 0.712, -0.700), (0.144, 0.752, -0.684)]
## See beast_parts.mane: a shaggy hump that thins out toward the hips.
MANE = [
    (-0.395, 20, 0.130, 0.052, "accent"), (-0.390, 66, 0.125, 0.052, "accent"), (-0.380, 116, 0.120, 0.052, "accent"),
    (-0.335, 0, 0.160, 0.062, "accent"), (-0.325, 42, 0.165, 0.064, "accent"), (-0.310, 150, 0.130, 0.058, "hair"),
    (-0.265, 20, 0.185, 0.068, "accent"), (-0.245, 58, 0.170, 0.066, "accent"), (-0.200, 0, 0.190, 0.068, "accent"), (-0.165, 36, 0.180, 0.066, "accent"),
    (-0.110, 12, 0.165, 0.060, "accent"), (-0.095, 52, 0.150, 0.058, "accent"), (-0.030, 0, 0.140, 0.052, "hair"), (-0.010, 32, 0.130, 0.050, "hair"), (0.070, 10, 0.110, 0.044, "hair"),
]
## Fur that hangs from the elbows and the back of the forelegs: place, out of the skin, length and width.
SLEEVES = [((0.262, 0.330, -0.115), 0.130, 0.046), ((0.300, 0.290, -0.150), 0.120, 0.042), ((0.258, 0.245, -0.125), 0.115, 0.044)]


## Over the shoulders, so that no edge shows where the forelegs begin, and under the chin.
CAPS = [((0.170, 0.640, -0.290), (0.8, 0.6, -0.2), 0.170, 0.060, "accent"), ((0.215, 0.590, -0.225), (1, 0.4, 0), 0.170, 0.060, "hair")]
BEARD = [(0.0, -0.640, 0.105), (0.055, -0.590, 0.090)]


def _head():
    throat = sweep([(0, 0.665, -0.320), (0, 0.680, -0.380), (0, 0.680, -0.450), (0, 0.645, -0.540), (0, 0.625, -0.690)], [0.09, 0.112, 0.110, 0.080, 0.062], "inner", (0, 1, 0), 0.75, part.FIVE)
    skull = sweep([(0, 0.650, -0.310), (0, 0.680, -0.345), (0, 0.692, -0.390), (0, 0.690, -0.430), (0, 0.690, -0.450)], [0.10, 0.128, 0.142, 0.134, 0.09], "hide", (0, 1, 0.2), 0.86)
    upper = part.teeth([((0.080, 0.614, -0.565), 0.034, 0.015), ((0.072, 0.610, -0.628), 0.040, 0.016), ((0.046, 0.608, -0.694), 0.052, 0.017)], -1)
    return [Piece(throat, "floor", rigid("head")), Piece(skull, "floor", rigid("head")),
            Piece(part.face(FACE, [("inner", SOCKET), ("glow", EYE)]), "floor", rigid("head"), "plate"),
            *pair(Piece(sweep(BROW, [0.012, 0.028, 0.022, 0.004], "hide", (0, 1, 0), section=DIAMOND), "floor", rigid("head"), "plate")),
            Piece(part.nose((0, 0.660, -0.703), 0.036, 0.030, 0.034), "floor", rigid("head"), "cut"), Piece(upper, "floor", rigid("head"), "cut")]


def _jaw():
    lower = part.teeth([((0.098, 0.594, -0.570), 0.040, 0.016), ((0.050, 0.582, -0.712), 0.044, 0.016), ((0.018, 0.582, -0.718), 0.032, 0.013)], 1)
    tongue = sweep([(0, 0.640, -0.480), (0, 0.606, -0.550), (0, 0.588, -0.620), (0, 0.584, -0.665)], [0.04, 0.058, 0.052, 0.02], "tongue", (0, 1, 0), 0.30, DIAMOND)
    tusk = sweep(TUSK, [0.026, 0.030, 0.024, 0.014, 0.004], "metal", (1, 0, 0), section=part.FIVE)
    beard = Form().merge(*(part.tuft((side * across, 0.528, along), (0, -1, 0), (0, -0.55, 0.8), long, 0.036) for across, along, long in BEARD for side in {1, -1 if across else 1}))
    return [Piece(tongue, "floor", rigid("jaw")), Piece(beard, "floor", rigid("jaw"), "cut"), Piece(part.jaw(JAW), "floor", rigid("jaw"), "plate"), Piece(lower, "floor", rigid("jaw"), "cut"),
            *pair(Piece(tusk, "floor", rigid("jaw"), "plate"))]


def _worn_head():
    pieces = [*_head(), *_jaw(), *pair(Piece(part.ear(*EAR, 0.040), "floor", rigid("ear_r"), "cut"))]
    for piece in pieces:
        piece.form.points = [np.array(_worn(point)) for point in piece.form.points]
    return pieces


def _fur():
    spine = along("hips", ("waist", 0.060, -0.05), ("torso", -0.070, -0.05), ("neck", -0.365, -0.03), axis=2)
    sleeve = Form().merge(*(part.tuft(at, (0.3, 0, 1), (0.1, -1, 0.35), long, wide) for at, long, wide in SLEEVES))
    caps = Form().merge(*(part.tuft(at, out, (0.25, -0.7, 0.75), long, wide, tip) for at, out, long, wide, tip in CAPS))
    return [*pair(Piece(caps, "floor", rigid("shoulder_r"), "cut")), Piece(part.mane(TRUNK, MANE), "floor", spine, "cut"), *pair(Piece(sleeve, "floor", rigid("fore_r"), "cut"))]


def _tail():
    follow = along("hips", ("tail_root", 0.300, 0.02), ("tail_tip", 0.380, 0.02), axis=2)
    end = part.tuft(TAIL[3], (0, 0, 1), (0, -1, 0.1), 0.110, 0.042, "accent")
    for out in ((0.8, 0, 0.4), (-0.8, 0, 0.4)):
        end.merge(part.tuft(TAIL[2], out, (0, -1, 0.1), 0.110, 0.036, "hair"))
    return [Piece(sweep(TAIL, [0.03, 0.040, 0.032, 0.02], "hide", (0, 1, 0.01), section=part.FIVE), "floor", follow), Piece(end, "floor", follow, "cut")]


def pieces():
    return [part.skin(TRUNK, [HIND_LEG, FORE_LEG]), *part.claws(FORE_LEG, "fingers_r", 0.115, 0.030), *part.claws(HIND_LEG, "toes_r", 0.065, 0.022), *_worn_head(), *_fur(), *_tail()]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("332c3e"), cloth=rgb("6a6478"), under=rgb("3a3644"), metal=rgb("cfc8bc"), trim=rgb("c9a25a"),
                    hide=rgb("6a6276"), dark=rgb("423a4e"), inner=rgb("1d1a24"), tongue=rgb("6b3440"), **TINTED),
    pieces=pieces,
)
