"""The youngest of the Heirs: stout, behind a shield with the arms of the house, with a short sword. From the robe it
took the collar of ermine."""
import numpy as np

from characters import foe_parts as foe
from characters import heir_parts as heir
from kit.body.body import Body
from kit.body.skin import rigid
from kit.body.weapon import Weapon
from kit.character import Character
from kit.parts.shields import BAR, TO_ARM, TURNED
from kit.shapes.form import Form, sweep
from kit.shapes.patch import Pattern, wrap
from kit.shapes.piece import Piece

BODY = Body(bulk=1.24, size=0.97, head=1.02, trunk=1.0, shoulders=1.0, thigh=1.0, shin=1.02)
SKIRT = foe.skirt_sheet(BODY.bulk, [(0.02, 0.140, 0.118), (-0.20, 0.176, 0.156), (-0.42, 0.202, 0.186)])
SOCKET = [(0.016, 0.142), (0.092, 0.126), (0.086, 0.098), (0.034, 0.104)]
EYE = [(0.028, 0.124), (0.082, 0.114), (0.078, 0.104), (0.040, 0.108)]
WIDE, TALL, TOP = 0.315, 1.02, 0.46


def _short_sword():
    blade = foe.tube([(0.060, 0.030, 0.012), (0.090, 0.046, 0.013), (0.560, 0.036, 0.010), (0.780, 0.002, 0.002)], "blade", 4, (True, False)).moved(turn=foe.AHEAD)
    glow = foe.tube([(0.10, 0.010, 0.0148), (0.46, 0.008, 0.0125), (0.54, 0.001, 0.011)], "glow", 4).moved(turn=foe.AHEAD)
    grip = foe.shaft([(-0.125, 0.012), (-0.115, 0.034), (-0.070, 0.034), (-0.060, 0.018), (0.050, 0.020)], ("trim", "trim", "trim", "leather"), 6)
    guard = [sweep(np.array([(0, 0, -0.058), (0.075, 0, -0.062), (0.125, 0, -0.100)]) * (side, 1, 1), [0.022, 0.020, 0.003], "trim", (0, 1, 0), 0.8, foe.SQUARE) for side in (-1, 1)]
    return foe.held(blade, glow, grip, *guard)


def _shield():
    """Tall, with three points above like a crown, and bent around the arm. It is drawn with its face to -Z."""
    def edge(along):
        return np.interp(along, [0.0, 0.07, 0.55, 0.82, 1.0], [0.96, 1.0, 0.92, 0.58, 0.03])

    def surface(across, along):
        x = across * edge(along) * WIDE
        points = 0.085 * np.where(np.isclose(np.abs(across), 0.5), 0.0, 1.0) * np.clip(1 - along / 0.07, 0, 1)
        return np.stack([x, TOP - TALL * along + points, -0.095 * (1 - (x / WIDE) ** 2) - 0.02 * np.sin(np.pi * along)], axis=-1)

    def on(x, y):
        return np.array([x, 0.06 + y, -0.095 * (1 - (x / WIDE) ** 2) - 0.030])
    front = wrap(Pattern(np.array([-1, -0.86, -0.5, 0, 0.5, 0.86, 1]), np.array([0, 0.07, 0.55, 0.82, 1.0]), lambda u, v: "trim" if abs(u) > 0.86 or v < 0.07 else "metal"), surface, 0.024, "wood")
    sign = heir.crown_sign(on, 0.21)
    if np.cross(sign.points[1] - sign.points[0], sign.points[-1] - sign.points[0])[2] > 0:
        sign.faces = [face[::-1] for face in sign.faces]
    strap = Form()
    for x in (0.01, -0.13):
        strap.merge(sweep([(x, 0.09, -0.06), (x, 0.06, 0.055), (x, -0.06, 0.055), (x, -0.09, -0.06)], [0.012] * 4, "leather", (1, 0, 0), 0.8, foe.SQUARE))
    return [Piece(form.moved(by=-BAR).moved(turn=TO_ARM @ TURNED), "grip_l", rigid("item_l"), "cut") for form in (front.merge(sign), strap)]


def pieces():
    b = BODY.bulk
    return [
        *heir.helm(1.06),
        heir.death_mask([(-0.060, 0.034, 0.134, 0.112), (0.000, 0.080, 0.152, 0.094), (0.080, 0.108, 0.160, 0.090), (0.150, 0.110, 0.160, 0.092), (0.205, 0.102, 0.150, 0.100)],
                        ("inner", SOCKET), ("glow", EYE), ("inner", [(0.001, 0.030), (0.030, 0.024), (0.027, 0.017), (0.001, 0.021)]), ("trim", [(0.050, 0.098), (0.064, 0.098), (0.068, 0.030), (0.057, 0.012), (0.048, 0.030)])),
        *heir.cuirass(b, 0.128, 0.170),
        foe.trunk(b, [(-0.07, 0.134, 0.114), (0.05, 0.122, 0.104), (0.14, 0.118, 0.102)], "under"),
        foe.mantle(b, [(0.500, 0.088, 0.086), (0.462, 0.190, 0.128), (0.300, 0.258, 0.176), (0.215, 0.272, 0.190)], ("fur", "fur", "cloth"), 12, 0.05),
        foe.skirt(b, SKIRT, [(0.065, 0.118, 0.100), (-0.18, 0.172, 0.152), (-0.36, 0.194, 0.178), (-0.42, 0.202, 0.186)], ("cloth", "cloth", "trim"), 10, 0.04),
        heir.faulds(b, SKIRT, [(0.066, 0.124, 0.106), (-0.07, 0.176, 0.164), (-0.165, 0.198, 0.186), (-0.195, 0.204, 0.192)]),
        *foe.belt(b, 0.144, 0.126), *foe.arms(b, "under", 1.05, 5), *foe.bracers(b), *foe.fists("iron", 1.25),
        *foe.legs(b, wide=1.02), *foe.greaves(b), *foe.boots(b, "iron", wide=1.0, shafts=False), _short_sword(), *_shield(),
    ]


CHARACTER = Character(body=BODY, palette=heir.COLOURS, pieces=pieces, sheets=[SKIRT], weapon=Weapon(near=0.10, reach=0.78, thick=0.045, edges=2), strapped=True)
