"""The cage of the Oubliette: bars from the hips to over the head, a rim like a crown, a lock that nobody has a key
for, and iron on its limbs. Its fists hang from the manacles on short chains. All of it breaks off, apart from the
manacles and the lowest ring, whose bars are torn off (`manacles` and `stumps`).

Measures of the cage are real ones, seen from the chest: `_seen` makes up for shoulders and hips that are wider."""
import numpy as np

from characters import foe_parts as foe
from kit.body.skin import ROLL, SHIN_PLATE, THIGH_PLATE, TORSO, rigid
from kit.shapes.form import Form, around, sweep
from kit.shapes.piece import Piece, pair

SHOULDERS, HIPS = 1.55, 1.36 ## as in the Body
THREE = [(np.cos(a), np.sin(a)) for a in np.radians((90, 210, 330))]
BARS = 8
BETWEEN = 22.5 ## degrees from the front to the first bar: the face looks out between two, and an arm reaches out on each side
## From below to above: height, half-width and half-depth.
SHAPE = np.array([(-0.060, 0.215, 0.205), (0.140, 0.280, 0.278), (0.440, 0.276, 0.292), (0.700, 0.222, 0.240)])
HOOP = 0.165
TOP = 0.665 ## where the rim begins


def _seen(form, wide=SHOULDERS):
    form.points = form.points / (wide, 1, 1)
    return form


def _at(height, out=0.0):
    return tuple(float(np.interp(height, SHAPE[:, 0], SHAPE[:, column])) + out for column in (1, 2))


def _place(degrees, height, out=0.0):
    return around(degrees, *_at(height, out), height)


def _bars():
    form = Form()
    for number in range(BARS):
        path = [_place(BETWEEN + 360 / BARS * number, height) for height in (-0.075, -0.060, *SHAPE[1:3, 0], TOP + 0.03)]
        form.merge(sweep(path, [0.034] * 5, "iron", lambda place: (place[0], 0, place[2]), 0.62, THREE))
    return form


def _hoop(height, tall, thick, stuff, out=0.004):
    """A flat ring around the bars, open below, where nobody looks."""
    wide, deep = _at(height, out)
    rows = [(height - tall, wide, deep), (height + tall, wide, deep), (height - tall * 0.6, wide - thick, deep - thick)]
    return foe.tube(rows, stuff, BARS, start=BETWEEN)


def _rim():
    """Heavy, and open above: the fire comes out between its spikes."""
    wide, deep = _at(TOP)
    rows = [(TOP, wide + 0.012, deep + 0.012), (TOP + 0.030, wide + 0.034, deep + 0.034), (TOP + 0.095, wide + 0.036, deep + 0.036), (TOP + 0.100, wide - 0.012, deep - 0.012), (TOP, wide - 0.006, deep - 0.006)]
    form = foe.tube(rows, ("trim", "accent", "trim", "iron"), BARS, start=BETWEEN)
    for number in range(BARS): # as thick as a thumb, over the bars
        degrees = BETWEEN + 360 / BARS * number
        root = around(degrees, wide + 0.012, deep + 0.012, TOP + 0.090)
        form.merge(foe.spike(root, (root[0] * 0.30, 0.25, root[2] * 0.30), 0.150 if number % 2 else 0.105, 0.056, "metal", 4))
    return form


def _rivets():
    form = Form()
    for number in range(BARS):
        degrees = BETWEEN + 360 / BARS * number
        for height, out in ((TOP + 0.062, 0.036),):
            place = _place(degrees, height, out)
            form.merge(foe.spike(place, (place[0], 0, place[2]), 0.022, 0.020, "trim", 3))
    return form


def _lock():
    """A plate between the two bars in front, with a keyhole that light falls through."""
    _wide, deep = _at(HOOP, 0.030)
    outline = [(-0.085, 0.075), (-0.085, -0.045), (0.0, -0.105), (0.085, -0.045), (0.085, 0.075), (0.0, 0.100)]
    n = len(outline)
    front = [(x * 0.92, HOOP + y * 0.92, -deep - 0.022) for x, y in outline]
    back = [(x, HOOP + y, -deep + 0.030) for x, y in outline]
    form = Form().add(front + back, [tuple(range(n)), *((i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n))], ["accent"] + ["trim"] * n).outward()
    hole = [(0.0, 0.050), (-0.026, 0.026), (-0.010, 0.004), (-0.020, -0.052), (0.020, -0.052), (0.010, 0.004), (0.026, 0.026)]
    face = tuple(range(len(hole)))[::-1]
    return form.merge(Form().add([(x, HOOP + y, -deep - 0.026) for x, y in hole], [face], "inner"))


def _greaves():
    """Iron tubes on the legs, wide below."""
    thigh = foe.tube([(-0.090, 0.098, 0.108), (-0.350, 0.104, 0.112)], "metal", 5)
    shin = foe.tube([(0.060, 0.056, 0.062, -0.020), (-0.040, 0.106, 0.120, -0.010), (-0.395, 0.130, 0.142, -0.006)], ("trim", "metal"), 6, (True, False), 30)
    return pair(Piece(thigh, "leg_r", THIGH_PLATE, "cut"), Piece(shin, "shin_r", SHIN_PLATE, "cut"))


def _shoes():
    sections = [(0.095, 0.075, 0.020), (-0.060, 0.092, 0.040), (-0.215, 0.080, -0.015)] # how far back, half-width, top
    points = [(x, y, z) for z, w, top in sections for x, y in ((-w, -0.047), (w, -0.047), (w * 0.72, top), (-w * 0.72, top))]
    faces = [(s * 4 + i, s * 4 + (i + 1) % 4, s * 4 + 4 + (i + 1) % 4, s * 4 + 4 + i) for s in range(2) for i in range(4)] + [(0, 3, 2, 1), (8, 9, 10, 11)]
    return pair(Piece(Form().add(points, faces, "iron").outward(), "foot_r", foe.SHOE, "plate"))


def link(at, way, across, long=0.056, wide=0.034, thick=0.015):
    """One of a chain, open in its middle and flat."""
    at, way, across = (np.asarray(each, float) for each in (at, way, across))
    path = [at + way * long, at + across * wide, at - way * long, at - across * wide]
    return sweep(path, [thick] * 4, "iron", np.cross(way, across), 1.0, [(1, 0), (-1, 0)], loop=True)


def _fist():
    """An iron gauntlet without an arm, on two links of chain. It hangs from the hand and is swung like a weapon."""
    chain = [link((0, 0, -0.045), (0, 0, -1), (1, 0, 0)), link((0, 0, -0.125), (0, 0, -1), (0, 1, 0))]
    cuff = foe.tube([(0.150, 0.070, 0.070), (0.160, 0.118, 0.110), (0.215, 0.100, 0.092)], ("trim", "trim"), 4, (True, False), 45)
    palm = foe.tube([(0.205, 0.124, 0.090), (0.255, 0.166, 0.112), (0.400, 0.156, 0.104)], "iron", 4, (False, True), 45)
    form = Form().merge(*chain, cuff.moved(turn=foe.AHEAD), palm.moved(turn=foe.AHEAD))
    for finger in range(4): # folded over the palm
        x, long = -0.084 + 0.056 * finger, (0.0, 0.012, 0.010, -0.008)[finger]
        form.merge(_block((x - 0.024, 0.060, -0.425 - long), (x + 0.024, 0.128 + long * 0.6, -0.290)))
    return form.merge(_block((-0.125, 0.050, -0.330), (-0.040, 0.150, -0.265)))


def _block(low, high, stuff="metal"):
    """A box without the side toward the palm."""
    (a, b, c), (d, e, f) = low, high
    points = [(a, b, c), (d, b, c), (d, b, f), (a, b, f), (a, e, c), (d, e, c), (d, e, f), (a, e, f)]
    form = Form().add(points, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], stuff).outward()
    form.faces, form.stuff = form.faces[1:], form.stuff[1:]
    return form


def _fists():
    return pair(Piece(_fist(), "grip_r", rigid("item_r"), "cut"))


def _pauldrons():
    return foe.shoulder_caps([(-0.150, 0.132, 0.146), (-0.110, 0.142, 0.156), (0.020, 0.118, 0.130), (0.090, 0.046, 0.052)], ("trim", "metal", "metal"), 5, tilt=20.0)


def pieces():
    body = Form().merge(_bars(), _hoop(HOOP, 0.026, 0.020, "iron"), _rim(), _rivets(), _lock())
    return [Piece(_seen(body), "torso", TORSO, "cut"), *_pauldrons(), *_greaves(), *_shoes(), *_fists()]


# What stays

def manacles():
    """Around the wrists, each with a link that nothing hangs from any more."""
    ring = foe.tube([(-0.135, 0.040, 0.044), (-0.150, 0.076, 0.082), (-0.230, 0.078, 0.084)], ("trim", "iron"), 6)
    return pair(Piece(ring, "fore_r", ROLL, "cut"))


def stumps():
    """The lowest ring, with bars that reach down like the teeth of a portcullis and like a torn skirt."""
    ring = _hoop(-0.060, 0.034, 0.024, "iron", out=0.012)
    long = [0.20, 0.13, 0.24, 0.16, 0.22, 0.14, 0.25, 0.17]
    for number in range(BARS):
        degrees = BETWEEN + 360 / BARS * number
        root, end = _place(degrees, -0.050), around(degrees, 0.285, 0.275, -0.050 - long[number])
        ring.merge(sweep([root, root * 0.6 + end * 0.4, end], [0.018, 0.034, 0.003], "iron", lambda place: (place[0], 0, place[2]), 0.6, THREE))
    return [Piece(_seen(ring, HIPS), "torso", rigid("hips"), "cut")]
