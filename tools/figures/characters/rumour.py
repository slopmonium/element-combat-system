"""The Rumour: a shroud with nothing in it that floats above the ground and runs out in a tail, as if dipped in
ink. Its head has three faces, one to each side, that all say something else. One blindfold covers the eyes of
all three: it has seen nothing itself."""
import numpy as np

from characters import foe_parts as foe
from kit.body.body import Body
from kit.body.skin import FORE, HAND, HEAD, OPEN_FINGER, hanging
from kit.body.standard import HIP_HEIGHT, Sheet
from kit.character import Character
from kit.shapes.form import Form, around
from kit.shapes.paint import palette, rgb
from kit.shapes.patch import Pattern, wrap
from kit.shapes.piece import Piece, pair
from settings import TINTED

BODY = Body(bulk=0.92, size=1.0, head=1.12, neck=1.15, shoulders=0.95, upper_arm=1.05, forearm=1.22, hand=1.25)
HEAD_HEIGHT = HIP_HEIGHT + 0.52

## The tail: height from the hips, half-width, half-depth, how far back.
TAIL = [(0.075, 0.100, 0.084, 0.0), (-0.12, 0.170, 0.150, -0.010), (-0.34, 0.190, 0.176, -0.030), (-0.58, 0.150, 0.142, -0.015), (-0.84, 0.088, 0.086, 0.080), (-1.10, 0.008, 0.008, 0.300)]
VEIL = [(0.19, 0.176, 0.190, 0.0), (-0.04, 0.185, 0.185, 0.015), (-0.32, 0.235, 0.215, 0.060), (-0.62, 0.285, 0.240, 0.110)]
SKIRT = Sheet("skirt", "hips", [60.0 * i for i in range(6)], [(HIP_HEIGHT + h, w * BODY.bulk, d * BODY.bulk, back) for h, w, d, back in TAIL[1:]], True)
LARGE = 1.22 ## the head carries three faces, so it is larger than that of a person
SCARF = Sheet("veil", "head", [135.0, 180.0, 225.0], [(HEAD_HEIGHT + h * LARGE, w * LARGE, d * LARGE, back * LARGE) for h, w, d, back in VEIL])

## What each face has to say: a smile, a whisper and a wail.
SMILE = [(0.0, 0.012), (0.0, 0.050), (0.040, 0.060), (0.094, 0.126), (0.066, 0.034), (0.034, 0.014)]
WHISPER = [(0.034 * np.cos(a), 0.050 + 0.046 * np.sin(a)) for a in np.linspace(-np.pi / 2, np.pi / 2, 5)]
WAIL = [(0.0, 0.116), (0.0, 0.066), (0.030, 0.050), (0.080, -0.006), (0.064, 0.074), (0.034, 0.106)]
FACE = [(-0.075, 0.018, 0.138, 0.128), (0.000, 0.058, 0.156, 0.116), (0.090, 0.096, 0.164, 0.104), (0.200, 0.106, 0.160, 0.104), (0.330, 0.080, 0.138, 0.112)]
SIDEWAYS = 104 ## degrees between the faces at the front and at the sides


def _turned(degrees):
    a = np.radians(degrees)
    return np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]])


def _mouth(half):
    """The right half of it and the left one, because the face has a ridge down its middle."""
    return [("inner", half), ("inner", [(-x, y) for x, y in half])]


def _enlarged(piece):
    piece.form.points = np.asarray(piece.form.points, float) * LARGE
    return piece


def _faces():
    looks = [(0, SMILE), (SIDEWAYS, WHISPER), (-SIDEWAYS, WAIL)]
    return [Piece(foe.mask(FACE, _mouth(mouth)).form.moved(turn=_turned(degrees)), "head", HEAD, "plate") for degrees, mouth in looks]


def _blindfold():
    band = foe.tube([(0.142, 0.194, 0.204), (0.200, 0.202, 0.212), (0.262, 0.198, 0.208)], "accent", 14, start=360 / 28)
    almond, slit = [(0.072, 0.202), (0.036, 0.230), (0.0, 0.240), (-0.036, 0.230), (-0.072, 0.202), (-0.036, 0.174), (0.0, 0.164), (0.036, 0.174)], [(0.013, 0.202), (0.0, 0.232), (-0.013, 0.202), (0.0, 0.172)]
    for layer, (stuff, polygon) in enumerate((("glow", almond), ("inner", slit))):
        points = np.array([(x, y, -0.217 - 0.003 * layer + (abs(x) * 0.22 if layer == 0 else 0)) for x, y in reversed(polygon)])
        band.merge(Form().add(points, [tuple(range(len(points)))], stuff))
    return Piece(band, "head", HEAD, "cut")


def _ends():
    """The ends of the blindfold, tied at the back, over the cloth that hangs there."""
    result = Form()
    for side, long in ((-1, 0.74), (1, 0.58)):
        rows = []
        for share in np.linspace(0, 1, 5):
            height = 0.205 - long * share
            back = np.interp(-height, [-row[0] for row in VEIL], [row[2] + row[3] for row in VEIL]) + 0.034
            middle = side * (0.018 + 0.110 * share)
            wide = 0.020 + 0.020 * share
            rows += [(middle - wide, height + (0.02 if share == 1 else 0), back), (middle + wide, height - (0.03 if share == 1 else 0), back)]
        result.add(rows, [(i * 2 + 2, i * 2 + 3, i * 2 + 1, i * 2) for i in range(4)], "accent")
    knot = foe.tube([(0.160, 0.020, 0.014, 0.218), (0.202, 0.042, 0.030, 0.218), (0.246, 0.020, 0.014, 0.218)], "accent", 6, (True, True))
    return [Piece(foe.lined(result, "lining", 0.008), "head", hanging(SCARF)), Piece(knot, "head", HEAD, "cut")]


def _hood():
    """One cloth over all three faces: a cap that rises to a soft point, strips that come down between the faces,
    and the rest at the back."""
    cap = foe.tube([(0.268, 0.184, 0.195), (0.340, 0.178, 0.190, 0.004), (0.430, 0.134, 0.150, 0.026), (0.510, 0.072, 0.086, 0.084), (0.585, 0.004, 0.004, 0.190)], "cloth", 12, start=15)
    for corner in range(12): # arches over the faces
        degrees = (15 + corner * 30) % 360
        if any(abs((degrees - middle + 180) % 360 - 180) < 32 for middle in (0, SIDEWAYS, -SIDEWAYS)):
            cap.points[corner, 1] += 0.050
    strips = Form()
    for side in (-1, 1):
        rows = [(0.310, 30, 76, 0.176), (0.200, 38, 66, 0.176), (0.060, 40, 64, 0.180), (-0.110, 28, 76, 0.215)]
        points = [around(np.array([side * low, side * (low + high) / 2, side * high]), out + 0.002, out + 0.006, height)[k] for height, low, high, out in rows for k in range(3)]
        faces = [(band * 3 + k, band * 3 + k + 1, band * 3 + k + 4, band * 3 + k + 3)[::side] for band in range(3) for k in range(2)]
        strips.add(points, faces, "cloth")
    return [Piece(foe.lined(cap, below=0.36, gap=0.010), "head", HEAD), Piece(foe.lined(strips, gap=0.008), "head", HEAD)]


def _veil():
    table = np.array(VEIL)

    def surface(degrees, height):
        width, depth, back = (np.interp(-height, -table[:, 0], table[:, i]) for i in (1, 2, 3))
        fold = np.where(np.round((degrees - 136) / 88 * 6) % 2 == 0, 1.0, -1.0)
        hang = np.clip((0.1 - height) / 0.7, 0, 1)
        return around(degrees, width * (1 + 0.12 * fold * hang), depth * (1 + 0.12 * fold * hang), height - 0.075 * fold * (height < -0.55), back)
    pattern = Pattern(np.linspace(136, 224, 7), np.array([-0.62, -0.46, -0.20, 0.06, 0.300]), lambda _u, v: "under" if v < -0.46 else "ash" if v < -0.20 else "cloth")
    return Piece(wrap(pattern, surface, 0.012, "inner"), "head", hanging(SCARF))


def _tail():
    b = BODY.bulk
    form = foe.tube([(h, w * b, d * b, back) for h, w, d, back in TAIL], ("cloth", "cloth", "ash", "ash", "under"), 10, start=18)
    last = len(TAIL) * 10
    form.points[last - 20:last - 10, 0] += 0.035 # the last of it drifts to one side, as smoke does
    form.points[last - 10:last, 0] -= 0.060
    return Piece(foe.lined(form, below=-0.33), "hips", hanging(SKIRT))


def _rags():
    """A second layer from the waist, torn into points."""
    b = BODY.bulk
    form = foe.tube([(0.080, 0.112 * b, 0.096 * b), (-0.100, 0.205 * b, 0.185 * b, -0.006), (-0.540, 0.320 * b, 0.300 * b, 0.030)], ("cloth", "ash"), 10, start=18)
    form.points[20:30:2] = form.points[10:20:2] * (1.22, 1, 1.22) + (0, -0.20, 0)
    return Piece(foe.lined(form, below=0.081), "hips", hanging(SKIRT))


def _sleeves():
    b = BODY.bulk
    rows = [(0.050, 0.030, 0.032), (0.020, 0.046, 0.050), (-0.070, 0.066, 0.074, 0.006), (-0.180, 0.092, 0.126, 0.040), (-0.255, 0.114, 0.190, 0.095)]
    form = foe.tube([(h, w * b, d * b, *back) for h, w, d, *back in rows], ("cloth", "cloth", "cloth", "ash"), 8, (True, False), start=22.5)
    low = form.points[32:40]
    low[:, 1] -= np.clip(low[:, 2], -0.05, 0.3) * 0.9 # it hangs lower at the back
    low[::2, 1] += 0.035
    return pair(Piece(foe.lined(form, below=-0.06), "fore_r", FORE))


def _hands():
    """Long fingers, as white as the faces. The first stays straight whatever the others do."""
    palm = foe.tube([(0.085, 0.020, 0.024), (0.040, 0.022, 0.036), (-0.010, 0.020, 0.042)], "bone", 6, (False, True))
    curling = Form()
    for z, long, aside in ((-0.004, 0.170, 0.02), (0.018, 0.155, 0.10), (0.036, 0.120, 0.22)):
        curling.merge(foe.spike((0, 0.005, z), (0, -1, aside), long, 0.018, "bone", 4))
    first = foe.spike((0, 0.005, -0.028), (0, -1, -0.12), 0.200, 0.019, "bone", 4)
    thumb = foe.spike((-0.004, 0.045, -0.026), (-0.35, -0.75, -0.62), 0.100, 0.013, "bone", 4)
    return pair(Piece(Form().merge(palm, first, thumb), "grip_r", HAND, "cut"), Piece(curling, "grip_r", OPEN_FINGER, "cut"))


def pieces():
    b = BODY.bulk
    return [
        *(_enlarged(piece) for piece in (*_faces(), _blindfold(), *_ends(), *_hood(), _veil(), foe.skull(size=1.1))),
        foe.trunk(b, [(0.03, 0.112, 0.094), (0.21, 0.120, 0.100), (0.34, 0.145, 0.110), (0.43, 0.115, 0.088)], "cloth"),
        foe.mantle(b, [(0.495, 0.080, 0.076), (0.445, 0.200, 0.128), (0.300, 0.270, 0.170), (0.190, 0.296, 0.196)], ("ash", "cloth", "ash"), 10, 0.075),
        _tail(), _rags(),
        *foe.arms(b, wide=0.92, bands=4), *_sleeves(), *_hands(),
    ]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("3a2a26"), cloth=rgb("c4bacb"), ash=rgb("9184a0"), under=rgb("44355a"), metal=rgb("ece2d2"), bone=rgb("ece6da"), trim=rgb("c9a25a"), inner=rgb("1d1a24"), **TINTED),
    pieces=pieces, sheets=[SKIRT, SCARF], open_hands=True,
)
