"""The Doorward: somebody who has shut themselves in, and longs to be gone. This is who steps out once the door is
broken: a thin runner on long legs, wrapped tight, with ribbons at the back and a face like a lock. The key to the
door is as long as they are tall. The door and the blanket are in doorward_door.py."""
import numpy as np

from characters import doorward_door as door
from characters import foe_parts as foe
from kit.body.body import Body
from kit.body.skin import FORE, HEAD, NECK, SPINE, hanging, rigid
from kit.body.standard import HIP_HEIGHT, Sheet
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.form import Form, around, sweep
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

BODY = Body(bulk=0.90, size=1.0, head=0.98, neck=1.15, trunk=0.90, shoulders=0.95, upper_arm=1.02, forearm=1.08, thigh=1.13, shin=1.20, foot=1.05)
THREE = [(np.cos(a), np.sin(a)) for a in np.radians((90, 210, 330))]
KEYHOLE = [(0.0, 0.068), (0.0, 0.186), (0.022, 0.177), (0.030, 0.154), (0.022, 0.132), (0.011, 0.122), (0.022, 0.068)]
RIBBONS = Sheet("ribbon", "torso", [158.0, 202.0], [(HIP_HEIGHT + 0.44, 0.075, 0.075, 0.020), (HIP_HEIGHT + 0.20, 0.100, 0.100, 0.075), (HIP_HEIGHT - 0.06, 0.140, 0.130, 0.110), (HIP_HEIGHT - 0.34, 0.190, 0.170, 0.150)])


def _head():
    """Drawn out to the back, as if the wind had shaped it."""
    cowl = foe.tube([(-0.060, 0.056, 0.060, 0.004), (0.030, 0.076, 0.092, 0.012), (0.140, 0.092, 0.118, 0.018), (0.240, 0.074, 0.112, 0.034), (0.300, 0.026, 0.060, 0.080)], ("cloth", "accent", "cloth", "cloth"), 6, (False, True), 30)
    peak = foe.spike((0, 0.230, 0.110), (0, 0.10, 1), 0.110, 0.060, "cloth", 4)
    face = foe.mask([(-0.050, 0.020, 0.122, 0.100), (0.050, 0.066, 0.134, 0.070), (0.150, 0.090, 0.130, 0.052), (0.262, 0.052, 0.100, 0.060)], [("inner", KEYHOLE_EDGE), ("glow", KEYHOLE)], "metal", "cut")
    return [Piece(cowl, "head", NECK, "cut"), Piece(peak, "head", HEAD, "cut"), face]


def _around(polygon, wider):
    """The same half of a shape, larger by a few millimetres."""
    return [(max(x + (wider if x > 0 else 0), 0.0), 0.127 + (y - 0.127) * (1 + wider * 16)) for x, y in polygon]


KEYHOLE_EDGE = _around(KEYHOLE, 0.009)


def _limbs(b):
    """Bound with strips from the joints down."""
    arm = foe.tube([(h, w * b, d * b) for h, w, d in [(0.040, 0.036, 0.040), (-0.040, 0.056, 0.058), (-0.235, 0.042, 0.046), (-0.300, 0.044, 0.048), (-0.360, 0.048, 0.050), (-0.420, 0.040, 0.044), (-0.500, 0.032, 0.034)]], ("cloth", "cloth", "wrap", "accent", "wrap", "wrap"), 6, start=30)
    thigh = foe.tube([(h, w * b, d * b) for h, w, d in [(0.020, 0.080, 0.090), (-0.200, 0.070, 0.078), (-0.410, 0.048, 0.054), (-0.500, 0.052, 0.058)]], ("cloth", "cloth", "wrap"), 6, start=30)
    shin = foe.tube([(h, w * b, d * b, *back) for h, w, d, *back in [(-0.040, 0.054, 0.060), (-0.130, 0.056, 0.066, 0.008), (-0.180, 0.054, 0.064, 0.008), (-0.270, 0.044, 0.050, 0.006), (-0.385, 0.036, 0.042, 0.004)]], ("wrap", "accent", "wrap", "wrap"), 6, start=30)
    foot = [(0.066, 0.030, 0.030), (-0.040, 0.040, 0.044), (-0.205, 0.022, -0.030)] # how far back, half-width, top
    points = [(x, y, z) for z, w, top in foot for x, y in ((-w, -0.05), (w, -0.05), (w * 0.6, top), (-w * 0.6, top))]
    shoe = Form().add(points, [(s * 4 + i, s * 4 + (i + 1) % 4, s * 4 + 4 + (i + 1) % 4, s * 4 + 4 + i) for s in range(2) for i in range(4)] + [(0, 3, 2, 1), (8, 9, 10, 11)], "under").outward()
    return pair(Piece(arm, "arm_r", foe.SLEEVE), Piece(thigh, "leg_r", foe.LEG), Piece(shin, "shin_r", foe.ANKLE_CLOTH), Piece(shoe, "foot_r", foe.SHOE, "plate"))


def _ribbons():
    """Two long ends of what the trunk is wrapped in."""
    form = Form()
    heights, wide, deep, back = np.array(RIBBONS.outline).T
    for degrees, long in ((154, 1.0), (206, 0.80)):
        rows = []
        for share in np.linspace(0, long, 4):
            height = float(np.interp(share, np.linspace(0, 1, len(heights)), heights))
            middle = around(degrees, *(float(np.interp(-height, -heights, each)) for each in (wide, deep)), height, float(np.interp(-height, -heights, back)))
            half = 0.018 + 0.030 * share
            rows += [middle + (-half, 0.022 * (share == long), 0), middle + (half, -0.045 * (share == long), 0)]
        form.add(rows, [(i * 2 + 2, i * 2 + 3, i * 2 + 1, i * 2) for i in range(3)], "accent")
    form.points = form.points - (0, HIP_HEIGHT + 0.05, 0)
    return Piece(foe.lined(form, "lining", 0.008), "torso", hanging(RIBBONS))


def _keys():
    """Those of all the houses that were ever shut behind them, on a ring at the hip."""
    at = np.array((0.150, 0.045, -0.035))
    turn = np.linspace(0, 2 * np.pi, 7)[:-1]
    ring = sweep([at + (0.006, np.cos(a) * 0.050 - 0.045, np.sin(a) * 0.050) for a in turn], 0.009, "trim", (1, 0, 0), section=THREE, loop=True)
    for z, long, lean in ((-0.030, 0.105, -0.25), (0.004, 0.130, 0.0), (0.036, 0.095, 0.3)):
        top = at + (0.014, -0.086 + abs(z) * 0.5, z)
        way, side = np.array((0.03, -1, lean)), np.array((0, lean, 1.0))
        bow, end = top + way * 0.022, top + way * long
        ring.add([top, bow + side * 0.020, bow + side * 0.006 + way * 0.018, end + side * 0.006, end - side * 0.006, bow - side * 0.006 + way * 0.018, bow - side * 0.020], [(0, 1, 2, 3, 4, 5, 6)], "metal")
        ring.add([end - way * 0.030 + side * 0.005, end - way * 0.030 + side * 0.026, end - way * 0.006 + side * 0.026, end - way * 0.006 + side * 0.005], [(0, 1, 2, 3)], "metal")
    return Piece(ring, "hips", rigid("hips"), "cut")


def _great_key():
    """A halberd in the shape of a key: the bit is its blade, and the bow at the other end balances it."""
    shaft = foe.shaft([(-0.560, 0.017), (0.150, 0.017), (0.200, 0.030), (0.240, 0.017), (0.900, 0.019), (0.945, 0.034), (0.965, 0.022), (1.120, 0.002)], ("iron", "trim", "trim", "iron", "trim", "trim", "blade"), 5, (False, False))
    bit = [(0.010, -0.620), (0.160, -0.585), (0.250, -0.610), (0.238, -0.690), (0.150, -0.686), (0.150, -0.722), (0.244, -0.728), (0.252, -0.810), (0.150, -0.806), (0.150, -0.842), (0.262, -0.850), (0.240, -0.950), (0.010, -0.900)]
    n = len(bit)
    plate = Form()
    for side in (-1, 1): # thick at the shaft and sharp at the edge
        points = [(x, side * np.interp(x, [0.0, 0.26], [0.016, 0.004]), z) for x, z in bit]
        for face in ((0, 1, 4, 5, 8, 9, 12), (1, 2, 3, 4), (5, 6, 7, 8), (9, 10, 11, 12)):
            plate.add([points[i] for i in face], [tuple(range(len(face)))[::side]], "accent")
    edge = [(x, side * np.interp(x, [0.0, 0.26], [0.016, 0.004]), z) for side in (-1, 1) for x, z in bit]
    plate.add(edge, [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)], "blade")
    bow = Form()
    turn = np.linspace(0, 2 * np.pi, 9)[:-1]
    bow.merge(sweep([(np.cos(a) * 0.115, 0, 0.665 + np.sin(a) * 0.115) for a in turn], 0.020, "trim", (0, 1, 0), section=THREE, loop=True))
    return foe.held(shaft, plate, bow)


def pieces():
    b = BODY.bulk
    return [
        *_head(), foe.trunk(b, [(-0.070, 0.118, 0.104), (0.050, 0.098, 0.088), (0.150, 0.102, 0.090), (0.225, 0.116, 0.104), (0.340, 0.150, 0.112), (0.430, 0.112, 0.082), (0.490, 0.050, 0.056)], ("cloth", "wrap", "accent", "wrap", "cloth", "accent"), 7),
        foe.strap(b, (-60, 0.10), (34, 0.42), "wrap"), *foe.belt(b, 0.122, 0.108, "leather", 0.020, 0.075), _keys(),
        *_limbs(b), *foe.fists("leather", 1.0), _ribbons(), _great_key(),
    ]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("3a2a26"), cloth=rgb("5d6076"), under=rgb("3a3d50"), metal=rgb("a9a7b4"), blade=rgb("c9ccd6"), iron=rgb("5f5c69"), wrap=rgb("a39ba6"), trim=rgb("c9a25a"),
                    wood=rgb("8f6650"), plank=rgb("a5765a"), quilt=rgb("a8937f"), patch=rgb("7d6a66"), tile=rgb("8a4f4a"), inner=rgb("1d1a24"), **TINTED),
    pieces=pieces, shell=door.pieces, sheets=[RIBBONS], weapon=Weapon(near=-0.76, reach=1.12, thick=0.04, edges=1, second=0.40), strapped=True,
)
