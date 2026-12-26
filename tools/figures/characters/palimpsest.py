"""The Palimpsest: a beast that was written over. This is what tears itself out of its wrappings: a gaunt, sloping
hunter with a mane, the broad jaws of a hyena and the forepaws of a bear. The strips of parchment are in
palimpsest_wraps.py."""
import numpy as np

from characters import beast_parts as part
from characters import palimpsest_wraps as wraps
from characters.palimpsest_shape import FACE, FORE_LEG, HIND_LEG, JAW, TRUNK, WORN, dressed, worn
from kit.body.beast import Beast
from kit.body.skin import along, rigid
from kit.character import Character
from kit.shapes.form import Form, sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

SIZE = 2.2 ## how many times its measures it is tall: a metre and a half at the shoulders
DIAMOND = [(1, 0), (0, 1), (-1, 0), (0, -1)]

EAR = [(0.094, 0.768, -0.400), (0.136, 0.812, -0.365), (0.156, 0.822, -0.318)]
TAIL = [(0, 0.372, 0.375), (0, 0.360, 0.440), (0, 0.305, 0.500), (0, 0.235, 0.525)]
BODY = Beast(size=SIZE, joints={
    "hips": ("", (0, 0.385, 0.270), (0, 0.405, 0.130)), "waist": ("hips", (0, 0.405, 0.130), (0, 0.465, -0.020)), "torso": ("waist", (0, 0.465, -0.020), (0, 0.505, -0.350)),
    "neck": ("torso", (0, 0.505, -0.350), WORN), "head": ("neck", WORN, worn((0, 0.640, -0.650))),
    "shoulder_r": ("torso", (0.075, 0.610, -0.210), (0.175, 0.470, -0.265)), "arm_r": ("shoulder_r", (0.175, 0.470, -0.265), (0.202, 0.290, -0.200)),
    "fore_r": ("arm_r", (0.202, 0.290, -0.200), (0.196, 0.100, -0.262)), "hand_r": ("fore_r", (0.196, 0.100, -0.262), (0.199, 0.040, -0.300)),
    "fingers_r": ("hand_r", (0.199, 0.040, -0.300), (0.200, 0.022, -0.415)),
    "leg_r": ("hips", (0.100, 0.355, 0.265), (0.138, 0.237, 0.185)), "shin_r": ("leg_r", (0.138, 0.237, 0.185), (0.122, 0.126, 0.319)),
    "foot_r": ("shin_r", (0.122, 0.126, 0.319), (0.125, 0.034, 0.270)), "toes_r": ("foot_r", (0.125, 0.034, 0.270), (0.125, 0.020, 0.172)),
    "jaw": ("head", worn((0, 0.655, -0.440)), worn((0, 0.580, -0.650))), "ear_r": ("head", worn(EAR[0]), worn(EAR[2])),
    "tail_root": ("hips", TAIL[0], TAIL[2]), "tail_tip": ("tail_root", TAIL[2], (0, 0.150, 0.530)),
})

SOCKET = [(0.30, 3.00), (0.46, 1.98), (0.80, 1.84), (0.76, 2.52)]
EYE = [(0.37, 2.86), (0.50, 2.18), (0.74, 2.02), (0.71, 2.46)]
## See beast_parts.mane. It is thickest on the neck, and a ridge of it goes on down the back.
MANE = [
    (-0.500, 0, 0.170, 0.050, "accent"), (-0.495, 50, 0.170, 0.050, "accent"), (-0.485, 112, 0.140, 0.046, "accent"),
    (-0.430, 24, 0.215, 0.054, "accent"), (-0.415, 80, 0.185, 0.052, "accent"),
    (-0.345, 0, 0.250, 0.058, "accent"), (-0.330, 44, 0.230, 0.056, "accent"),
    (-0.245, 16, 0.240, 0.056, "accent"), (-0.160, 0, 0.220, 0.052, "accent"), (-0.080, 0, 0.190, 0.046, "accent"), (0.000, 0, 0.160, 0.040, "accent"),
]
RIBS = [-0.105, -0.045, 0.015] ## places along the body


def _head():
    throat = sweep([(0, 0.665, -0.330), (0, 0.690, -0.430), (0, 0.645, -0.650)], [0.08, 0.100, 0.050], "inner", (0, 1, 0), 0.8, part.FIVE)
    skull = sweep([(0, 0.655, -0.315), (0, 0.690, -0.348), (0, 0.700, -0.392), (0, 0.698, -0.450)], [0.09, 0.118, 0.128, 0.09], "hide", (0, 1, 0.2), 0.94, part.FIVE)
    upper = part.teeth([((0.062, 0.632, -0.548), 0.040, 0.014), ((0.054, 0.628, -0.595), 0.044, 0.014), ((0.032, 0.626, -0.644), 0.080, 0.018)], -1)
    return [Piece(throat, "floor", rigid("head")), Piece(skull, "floor", rigid("head")),
            Piece(part.face(FACE, [("inner", SOCKET), ("accent", EYE)]), "floor", rigid("head"), "plate"),
            Piece(part.nose((0, 0.670, -0.665), 0.032, 0.028, 0.030), "floor", rigid("head"), "cut"), Piece(upper, "floor", rigid("head"), "cut")]


def _jaw():
    lower = part.teeth([((0.066, 0.606, -0.570), 0.036, 0.013), ((0.044, 0.590, -0.634), 0.058, 0.018)], 1)
    tongue = sweep([(0, 0.650, -0.470), (0, 0.630, -0.550), (0, 0.606, -0.630)], [0.030, 0.046, 0.016], "tongue", (0, 1, 0), 0.30, DIAMOND)
    return [Piece(tongue, "floor", rigid("jaw")), Piece(part.jaw(JAW), "floor", rigid("jaw"), "plate"), Piece(lower, "floor", rigid("jaw"), "cut")]


def _ribs():
    """They show through the skin on both sides."""
    form = Form()
    for place in RIBS:
        rows = []
        for degrees, back, wide in ((62, 0.0, 0.004), (90, 0.018, 0.012), (124, 0.020, 0.010), (146, -0.004, 0.002)):
            (at, out), (behind, _out) = part.on_skin(TRUNK, place + back - wide, degrees), part.on_skin(TRUNK, place + back + wide, degrees)
            rows += [at + out * 0.004, behind + out * 0.004]
        form.merge(Form().add(rows, [(i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1) for i in range(3)], "dark"))
    return pair(Piece(form, "floor", _spine(), "cut"))


def _spine():
    return along("hips", ("waist", 0.130, -0.05), ("torso", -0.020, -0.05), ("neck", -0.370, -0.03), axis=2)


def _tail():
    follow = along("hips", ("tail_root", 0.390, 0.02), ("tail_tip", 0.490, 0.02), axis=2)
    end = part.tuft(TAIL[3], (0, 0, 1), (0, -1, 0.1), 0.120, 0.042, "accent")
    return [Piece(sweep(TAIL, [0.03, 0.034, 0.024, 0.016], "hide", (0, 1, 0.01), section=part.FIVE), "floor", follow), Piece(end, "floor", follow, "cut")]


def pieces():
    ears = pair(Piece(part.ear(*EAR, 0.042), "floor", rigid("ear_r"), "cut"))
    return [part.skin(TRUNK, [HIND_LEG, FORE_LEG]), *part.claws(FORE_LEG, "fingers_r", 0.110, 0.025), *part.claws(HIND_LEG, "toes_r", 0.062, 0.019),
            *dressed([*_head(), *_jaw(), *ears]), *_ribs(), Piece(part.mane(TRUNK, MANE, 0.68), "floor", _spine(), "cut"), *_tail()]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("4a4356"), cloth=rgb("6a6478"), under=rgb("3a3644"), metal=rgb("cfc8bc"), trim=rgb("c9a25a"),
                    hide=rgb("67616f"), dark=rgb("413b4a"), inner=rgb("1d1a24"), tongue=rgb("6b3440"), paper=rgb("cdc2a6"), stained=rgb("a89a7c"), ink=rgb("2a2230"), **TINTED),
    pieces=pieces, shell=wraps.pieces, sheets=wraps.SHEETS,
)
