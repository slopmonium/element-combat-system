"""The Harrier: a bird of prey that never lands. Broad wings with fingers of dark feathers, a forked tail and
large talons that hang ready. Its brows, its eyes and bands on its feathers show what it is."""
import numpy as np

from characters import beast_parts as beast
from characters import bird_parts as bird
from characters.beast_parts import Trunk
from characters.bird_parts import Feather
from kit.body.beast import Beast
from kit.body.skin import along, rigid
from kit.character import Character
from kit.shapes.form import Form, sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

HIGH = 1.45 ## where the middle of its body hangs in the air
## The wing, from the shoulder out: each joint begins where the one before it ends.
SHOULDER, ELBOW, WRIST, KNUCKLE, END = (0.115, HIGH + 0.075, -0.165), (0.300, HIGH + 0.125, -0.075), (0.530, HIGH + 0.150, -0.215), (0.655, HIGH + 0.155, -0.170), (0.790, HIGH + 0.150, -0.080)
HIP, KNEE, HEEL, BALL = (0.080, HIGH - 0.070, 0.050), (0.108, HIGH - 0.195, -0.040), (0.098, HIGH - 0.330, 0.060), (0.098, HIGH - 0.450, 0.010)
NAPE, SKULL = (0, HIGH + 0.050, -0.300), (0, HIGH + 0.085, -0.375)
RUMP = (0, HIGH + 0.012, 0.270)
GAPE = (0, HIGH + 0.060, -0.420)

BODY = Beast(joints={
    "hips": ("", (0, HIGH, 0.200), (0, HIGH, 0.050)), "waist": ("hips", (0, HIGH, 0.050), (0, HIGH, -0.080)), "torso": ("waist", (0, HIGH, -0.080), NAPE),
    "neck": ("torso", NAPE, SKULL), "head": ("neck", SKULL, (0, HIGH + 0.070, -0.600)),
    "shoulder_r": ("torso", (0.050, HIGH + 0.060, -0.150), SHOULDER), "arm_r": ("shoulder_r", SHOULDER, ELBOW), "fore_r": ("arm_r", ELBOW, WRIST),
    "hand_r": ("fore_r", WRIST, KNUCKLE), "fingers_r": ("hand_r", KNUCKLE, END),
    "leg_r": ("hips", HIP, KNEE), "shin_r": ("leg_r", KNEE, HEEL), "foot_r": ("shin_r", HEEL, BALL), "toes_r": ("foot_r", BALL, (0.098, HIGH - 0.465, -0.085)),
    "spur_r": ("foot_r", BALL, (0.098, HIGH - 0.465, 0.070)),
    "jaw": ("head", GAPE, (0, HIGH + 0.022, -0.530)),
    "tail_root": ("hips", RUMP, (0, HIGH + 0.012, 0.420)), "tail_tip": ("tail_root", (0, HIGH + 0.012, 0.420), (0, HIGH + 0.012, 0.700)), "vane_r": ("tail_root", (0.030, HIGH + 0.010, 0.290), (0.200, HIGH + 0.010, 0.760)),
})

## See beast_parts.Trunk: deep in front, where the muscles of the wings are.
TRUNK = Trunk([(along_, HIGH + rise, wide, up, down) for along_, rise, wide, up, down in (
    (0.330, 0.012, 0.050, 0.026, 0.030), (0.250, 0.006, 0.088, 0.052, 0.064), (0.140, 0.000, 0.124, 0.082, 0.112), (0.020, 0.000, 0.152, 0.106, 0.146),
    (-0.100, 0.002, 0.166, 0.120, 0.166), (-0.205, 0.018, 0.150, 0.118, 0.156), (-0.285, 0.044, 0.116, 0.104, 0.122), (-0.350, 0.066, 0.098, 0.096, 0.098))],
    [0] * 6 + [0.1, 0.15], [("neck", -0.300, 0.03), ("torso", -0.080, 0.05), ("waist", 0.050, 0.05)])
## The head from its back to the root of the beak: place along, height, half-width, up, down.
HEAD = Trunk([(along_, HIGH + rise, wide, up, down) for along_, rise, wide, up, down in (
    (-0.300, 0.068, 0.092, 0.082, 0.086), (-0.350, 0.088, 0.120, 0.098, 0.106), (-0.410, 0.094, 0.124, 0.098, 0.096), (-0.470, 0.086, 0.094, 0.078, 0.066), (-0.515, 0.076, 0.052, 0.050, 0.036))], [0] * 5, [])

## Around the eye with a stripe below it, each part on one flat face of the head, and the eye: see _marked.
MASK = [[(-0.507, 62), (-0.470, 47), (-0.470, 88), (-0.507, 88)], [(-0.470, 47), (-0.412, 47), (-0.412, 88), (-0.470, 88)], [(-0.458, 91), (-0.414, 91), (-0.424, 128)]]
EYE = [(-0.482, 72), (-0.462, 60), (-0.428, 58), (-0.436, 76), (-0.462, 82)]

## Marks on its breast, one within each ring of the trunk, as outlines in the same words.
BARS = [[(front, 180), (front + 0.056, 137), (front + 0.034, 180)] for front in (-0.280, -0.196, -0.088)]
## The ruff that covers the seam of the neck, see beast_parts.mane.
RUFF = [(-0.262, 0, 0.115, 0.050, "pale"), (-0.268, 40, 0.115, 0.052, "pale"), (-0.272, 84, 0.110, 0.052, "pale")]

DARK_TIP = ((0.34, "hide"), (0.46, "accent"), (1.0, "dark"))
BANDED = ((0.62, "hide"), (0.80, "accent"), (1.0, "dark"))
## The long feathers at the end of the wing: root, degrees out from straight back, length and width.
PRIMARIES = [((0.545, -0.090), 22, 0.410, 0.105), ((0.590, -0.100), 34, 0.445, 0.100), ((0.635, -0.100), 45, 0.440, 0.094), ((0.680, -0.092), 56, 0.400, 0.086), ((0.715, -0.085), 67, 0.345, 0.076), ((0.735, -0.090), 79, 0.275, 0.062)]
## Those along its arm: how far out they grow, degrees, length.
SECONDARIES = [(0.150, -4, 0.300), (0.215, 0, 0.330), (0.280, 3, 0.345), (0.345, 7, 0.350), (0.410, 11, 0.355), (0.475, 16, 0.370)]
COVERTS = [(0.180, 0, 0.180), (0.260, 2, 0.190), (0.340, 6, 0.195), (0.420, 12, 0.200), (0.500, 20, 0.205), (0.575, 34, 0.200), (0.640, 50, 0.170)]
## The wing without its feathers, see bird_parts.plate. Between the shoulder and the wrist skin spans the bend.
WING = [(0.060, HIGH + 0.070, -0.225, 0.060, 0.090), (0.175, HIGH + 0.095, -0.222, 0.050, 0.076), (0.300, HIGH + 0.125, -0.226, 0.010, 0.062), (0.420, HIGH + 0.142, -0.244, -0.030, 0.054), (0.530, HIGH + 0.150, -0.262, -0.070, 0.048), (0.655, HIGH + 0.155, -0.215, -0.085, 0.036), (0.770, HIGH + 0.151, -0.112, -0.066, 0.016)]


def _way(degrees, rise=0.0):
    a = np.radians(degrees)
    return (np.sin(a), rise, np.cos(a))


def _height(out):
    """Of the wing, this far out."""
    return float(np.interp(out, [row[0] for row in WING], [row[1] for row in WING]))


def _wing():
    arm = along("shoulder_r", ("arm_r", SHOULDER[0], 0.05), ("fore_r", ELBOW[0], 0.06), ("hand_r", WRIST[0], 0.045), ("fingers_r", KNUCKLE[0], 0.05), axis=0)
    result = [Piece(bird.plate(WING, "hide", "under"), "floor", arm)]

    def moved(out):
        """A feather stays stiff, so all of it goes along with the place it grows from."""
        shares = {joint: float(share[0]) for joint, share in arm(np.array([[out, 0, 0]])).items()}
        return lambda points: {joint: np.full(len(points), share) for joint, share in shares.items()}
    for number, ((out, back), degrees, long, wide) in enumerate(PRIMARIES):
        root = (out, _height(out) - 0.004 + 0.005 * number, back)
        result.append(bird.grown([Feather(root, _way(degrees, 0.03), long, wide, DARK_TIP, "ash", roll=7, curl=0.055, outline=((0.0, 0.6), (0.34, 1.0), (0.46, 1.0), (0.80, 0.72), (1.0, 0.0)))], moved(out)))
    for number, (out, degrees, long) in enumerate(SECONDARIES):
        back = float(np.interp(out, [row[0] for row in WING], [row[3] for row in WING])) - 0.075
        result.append(bird.grown([Feather((out, _height(out) - 0.022 + 0.002 * number, back), _way(degrees, -0.03), long, 0.100, BANDED, roll=7, outline=((0.0, 0.7), (0.62, 1.0), (0.80, 0.92), (1.0, 0.0)))], moved(out)))
    for out, degrees, long in COVERTS:
        back = float(np.interp(out, [row[0] for row in WING], [row[3] for row in WING])) - 0.090
        result.append(bird.grown([Feather((out, _height(out) + 0.020, back), _way(degrees, -0.02), long, 0.112, ((1.0, "pale"),), "hide", roll=7, outline=((0.0, 0.7), (0.62, 1.0), (1.0, 0.0)))], moved(out)))
    return pair(*result)


def _leg():
    thigh = bird.trousers([(0.076, HIGH - 0.020, 0.070), (0.084, HIGH - 0.075, 0.050), (0.104, HIGH - 0.165, -0.010), (0.106, HIGH - 0.235, 0.000), (0.099, HIGH - 0.325, 0.055)], [0.05, 0.074, 0.066, 0.046, 0.016])
    shank = sweep([(0.103, HIGH - 0.270, 0.020), (0.098, HEEL[1] - 0.004, 0.058), (0.098, HIGH - 0.400, 0.032), (0.098, BALL[1] - 0.012, 0.006)], [0.016, 0.024, 0.019, 0.012], "dark", (0, 0, -1), section=bird.DIAMOND)
    front = Form().merge(*(bird.talon((BALL[0] + aside * 0.03, BALL[1], BALL[2]), (aside, -1), long, 0.019, 0.074) for aside, long in ((-0.50, 0.088), (0.0, 0.104), (0.50, 0.088))))
    back = bird.talon(BALL, (0, 1), 0.058, 0.019, 0.084)
    return pair(Piece(thigh, "floor", along("leg_r", ("shin_r", KNEE[1], -0.04)), "plate"), Piece(shank, "floor", along("shin_r", ("foot_r", HEEL[1], -0.02)), "cut"),
                Piece(front, "floor", rigid("toes_r"), "cut"), Piece(back, "floor", rigid("spur_r"), "cut"))


def _tail():
    """Two feathers in the middle, and on each side two that get longer: a fork."""
    def one(root, degrees, long, wide, low):
        return Feather((root, HIGH + 0.020 - low, 0.255), _way(degrees), long, wide, BANDED, roll=5, outline=((0.0, 0.5), (0.62, 1.0), (0.80, 0.86), (1.0, 0.0)))
    middle = Piece(bird.feather(one(0.0, 0, 0.400, 0.120, 0.0)), "floor", along("tail_root", ("tail_tip", 0.420, 0.02), axis=2), "cut")
    inner = bird.grown([one(0.022, 7, 0.445, 0.105, 0.007)], rigid("tail_root"))
    outer = bird.grown([one(0.036, 14, 0.520, 0.092, 0.014), one(0.046, 21, 0.640, 0.078, 0.021)], rigid("vane_r"))
    return [middle, *pair(inner, outer)]


def _marked(trunk, outline, stuff, above):
    """A flat mark on both sides of a part. The outline is places along it and degrees from its top."""
    points = [place + out * above for place, out in (beast.on_skin(trunk, *each) for each in outline)]
    turn = np.cross(points[1] - points[0], points[2] - points[0])
    form = Form().add(points, [tuple(range(len(points)))[::1 if turn @ beast.on_skin(trunk, *outline[0])[1] > 0 else -1]], stuff)
    return form.merge(form.mirrored())


def _two_toned(piece, trunk):
    """Pale below, from the beak to the belly."""
    form = piece.form
    for number, face in enumerate(form.faces):
        _x, height, place = form.points[list(face)].mean(0)
        if height < np.interp(-place, [-ring[0] for ring in trunk.rings], [ring[1] for ring in trunk.rings]):
            form.stuff[number] = "under"
    return piece


def _trunk():
    spine = along("hips", *((joint, begins, -reach) for joint, begins, reach in TRUNK.bends[::-1]), axis=2)
    bars = Form().merge(*(_marked(TRUNK, bar, "accent", 0.005) for bar in BARS))
    return [_two_toned(beast.skin(TRUNK, []), TRUNK), Piece(bars, "floor", spine), Piece(beast.mane(TRUNK, RUFF), "floor", rigid("neck"), "cut")]


def _head():
    skull = _two_toned(beast.skin(HEAD, []), HEAD).form
    beak = sweep([(0, HIGH + 0.086, -0.480), (0, HIGH + 0.096, -0.520), (0, HIGH + 0.092, -0.575), (0, HIGH + 0.062, -0.622), (0, HIGH + 0.006, -0.632)], [0.030, 0.046, 0.036, 0.022, 0.001], "beak", (0, 1, 0), 0.86, beast.FIVE)
    cere = sweep([(0, HIGH + 0.082, -0.470), (0, HIGH + 0.090, -0.500), (0, HIGH + 0.094, -0.528), (0, HIGH + 0.094, -0.540)], [0.04, 0.054, 0.050, 0.03], "accent", (0, 1, 0), 0.92, beast.FIVE)
    brow = sweep([(0.030, HIGH + 0.112, -0.528), (0.070, HIGH + 0.146, -0.490), (0.110, HIGH + 0.154, -0.430), (0.128, HIGH + 0.156, -0.362)], [0.008, 0.018, 0.018, 0.002], "pale", (0, 1, 0), 0.8, bird.DIAMOND)
    eyes = Form().merge(*(_marked(HEAD, part, "dark", 0.004) for part in MASK), _marked(HEAD, EYE, "glow", 0.008))
    return [Piece(eyes, "floor", rigid("head"), "cut"), Piece(skull, "floor", rigid("head")), Piece(beak, "floor", rigid("head"), "plate"), Piece(cere, "floor", rigid("head"), "cut"), *pair(Piece(brow, "floor", rigid("head"), "cut"))]


def _jaw():
    lower = sweep([(0, HIGH + 0.050, -0.440), (0, HIGH + 0.046, -0.490), (0, HIGH + 0.044, -0.545), (0, HIGH + 0.040, -0.585)], [0.030, 0.040, 0.028, 0.004], "beak", (0, 1, 0), 0.5, bird.DIAMOND)
    return [Piece(lower, "floor", rigid("jaw"), "plate")]


def pieces():
    return [*_trunk(), *_wing(), *_leg(), *_tail(), *_head(), *_jaw()]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("5e586a"), cloth=rgb("6a6478"), under=rgb("b8b2ae"), ash=rgb("6d6a7a"), metal=rgb("d8d0c0"), trim=rgb("c9a25a"),
                    hide=rgb("8d8894"), pale=rgb("b4aeb2"), dark=rgb("3a3648"), inner=rgb("1d1a24"), beak=rgb("cabfa8"), tongue=rgb("6b3440"), **TINTED),
    pieces=pieces,
)
