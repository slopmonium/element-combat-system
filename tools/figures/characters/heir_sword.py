"""The eldest of the Heirs: broad and upright, with a greatsword for both hands. From the robe it took the train."""
import numpy as np

from characters import foe_parts as foe
from characters import heir_parts as heir
from kit.body.body import Body
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.form import sweep

BODY = Body(bulk=1.12, head=0.96, neck=1.1, trunk=1.03, shoulders=1.06, thigh=1.06, shin=1.08)
SKIRT = foe.skirt_sheet(BODY.bulk, [(0.02, 0.140, 0.118), (-0.24, 0.178, 0.156), (-0.52, 0.210, 0.192)])
CAPE = foe.cape_sheet(BODY.bulk, 1.16)
SOCKET = [(0.014, 0.134), (0.092, 0.150), (0.090, 0.112), (0.034, 0.104)]
EYE = [(0.026, 0.120), (0.084, 0.132), (0.080, 0.118), (0.040, 0.108)]


def _greatsword():
    def flat(rows, stuff, columns=4):
        return foe.tube([(at, wide, thick) for at, wide, thick in rows], stuff, columns, (True, True)).moved(turn=foe.AHEAD)
    blade = flat([(0.150, 0.030, 0.012), (0.330, 0.032, 0.012), (0.350, 0.058, 0.014), (1.300, 0.046, 0.011), (1.520, 0.002, 0.002)], ("iron", "blade", "blade", "blade"))
    fuller = [flat([(0.36, 0.013, 0.0155), (0.98, 0.010, 0.0135), (1.10, 0.001, 0.012)], "glow")]
    grip = foe.shaft([(-0.295, 0.016), (-0.285, 0.036), (-0.235, 0.036), (-0.225, 0.018), (0.10, 0.021)], ("trim", "trim", "trim", "leather"), 6)
    guard = [sweep(np.array([(0, 0, -0.125), (0.10, 0, -0.130), (0.185, 0, -0.165), (0.205, 0, -0.235)]) * (side, 1, 1), [0.026, 0.024, 0.022, 0.003], "trim", (0, 1, 0), 0.8, foe.SQUARE) for side in (-1, 1)]
    lugs = [foe.spike((side * 0.025, 0, -0.335), (side, 0, -0.45), 0.075, 0.020, "blade") for side in (-1, 1)]
    return foe.held(blade, *fuller, grip, *guard, *lugs)


def pieces():
    b = BODY.bulk
    return [
        *heir.helm(1.04),
        heir.death_mask([(-0.085, 0.022, 0.128, 0.112), (-0.010, 0.070, 0.150, 0.096), (0.080, 0.100, 0.158, 0.092), (0.150, 0.106, 0.160, 0.094), (0.205, 0.100, 0.150, 0.100)],
                        ("inner", SOCKET), ("glow", EYE), ("inner", [(0.001, 0.016), (0.036, 0.013), (0.032, 0.006), (0.001, 0.007)]),
                        ("trim", [(0.0, -0.004), (0.013, -0.018), (0.0, -0.082), (-0.013, -0.018)]), ("trim", [(0.010, 0.150), (0.098, 0.176), (0.100, 0.162), (0.012, 0.140)])),
        *heir.cuirass(b, 0.126, 0.178, (0.020, 0.034, 0.014)),
        foe.trunk(b, [(-0.07, 0.132, 0.112), (0.05, 0.118, 0.100), (0.14, 0.114, 0.098)], "under"),
        heir.faulds(b, SKIRT, [(0.065, 0.122, 0.104), (-0.06, 0.172, 0.162), (-0.17, 0.196, 0.186), (-0.20, 0.202, 0.192)]),
        heir.panel(b, SKIRT, 25, 0.66), heir.panel(b, SKIRT, 25, 0.60, 180),
        *foe.belt(b, 0.142, 0.124), foe.cape(b, CAPE, 0.045, 5, "cloth", "fur", deep=0.13),
        *foe.arms(b, "under", 1.02, 5), *foe.bracers(b), *foe.fists("iron", 1.3),
        *foe.shoulder_caps([(-0.150, 0.118, 0.126), (-0.128, 0.128, 0.136), (-0.055, 0.112, 0.120), (-0.062, 0.140, 0.148), (0.020, 0.122, 0.130), (0.095, 0.040, 0.046)], ("trim", "iron", "iron", "metal", "metal"), 7),
        *foe.legs(b, wide=1.02), *foe.greaves(b), *foe.boots(b, "iron", wide=1.0, shafts=False), _greatsword(),
    ]


CHARACTER = Character(body=BODY, palette=heir.COLOURS, pieces=pieces, sheets=[CAPE, SKIRT], weapon=Weapon(near=0.16, reach=1.52, thick=0.05, edges=2, second=0.17))
