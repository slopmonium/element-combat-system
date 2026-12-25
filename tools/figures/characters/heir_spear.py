"""The second of the Heirs: tall and narrow, with a spear longer than itself. From the robe it took one side, which hangs
over the left shoulder."""
import numpy as np

from characters import foe_parts as foe
from characters import heir_parts as heir
from kit.body.body import Body
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.form import sweep

BODY = Body(bulk=0.96, head=0.92, neck=1.25, trunk=1.02, shoulders=1.02, upper_arm=1.05, forearm=1.05, thigh=1.12, shin=1.14)
SKIRT = foe.skirt_sheet(BODY.bulk, [(0.02, 0.140, 0.118), (-0.28, 0.186, 0.166), (-0.62, 0.232, 0.220)])
CAPE = foe.cape_sheet(BODY.bulk, 0.98, (190.0, 235.0, 280.0))
SOCKET = [(0.018, 0.120), (0.090, 0.158), (0.086, 0.130), (0.036, 0.104)]
EYE = [(0.028, 0.116), (0.084, 0.146), (0.080, 0.134), (0.040, 0.107)]


def _partisan():
    wood = foe.shaft([(-0.98, 0.003), (-0.90, 0.022), (-0.86, 0.017), (1.02, 0.017), (1.03, 0.030), (1.09, 0.026)], ("trim", "trim", "wood", "trim", "trim"), 6)
    leaf = foe.tube([(1.08, 0.022, 0.012), (1.20, 0.060, 0.014), (1.36, 0.046, 0.012), (1.66, 0.002, 0.002)], "blade", 4, (True, False)).moved(turn=foe.AHEAD)
    glow = foe.tube([(1.17, 0.014, 0.0165), (1.34, 0.012, 0.0145), (1.46, 0.001, 0.012)], "glow", 4).moved(turn=foe.AHEAD)
    flukes = [sweep(np.array([(0.012, 0, -1.10), (0.075, 0, -1.10), (0.120, 0, -1.15), (0.128, 0, -1.25)]) * (side, 1, 1), [0.020, 0.022, 0.018, 0.002], "trim", (0, 1, 0), 0.6, foe.SQUARE) for side in (-1, 1)]
    return foe.held(wood, leaf, glow, *flukes)


def _tails(degrees, band):
    """Two long tails behind, and nothing in front of the legs."""
    aside = min(degrees, 360 - degrees)
    if band == 0:
        return "cloth"
    if aside < 72 or 172 < aside:
        return None
    return "trim" if band == 3 else "cloth"


def pieces():
    b = BODY.bulk
    return [
        *heir.helm(0.96),
        heir.death_mask([(-0.100, 0.008, 0.134, 0.124), (-0.020, 0.050, 0.156, 0.108), (0.070, 0.090, 0.160, 0.092), (0.150, 0.098, 0.158, 0.094), (0.205, 0.092, 0.148, 0.100)],
                        ("inner", SOCKET), ("glow", EYE), ("inner", [(0.001, 0.014), (0.032, 0.018), (0.028, 0.010), (0.001, 0.006)]),
                        ("trim", [(0.052, 0.094), (0.062, 0.098), (0.040, -0.004)])),
        *heir.cuirass(b, 0.112, 0.164, (0.004, 0.022, 0.030)),
        foe.trunk(b, [(-0.07, 0.128, 0.108), (0.05, 0.110, 0.094), (0.14, 0.106, 0.092)], "under"),
        foe.skirt(b, SKIRT, [(0.070, 0.114, 0.096), (-0.10, 0.158, 0.138), (-0.34, 0.196, 0.178), (-0.62, 0.232, 0.220), (-0.66, 0.238, 0.226)], _tails, 14, 0.03, "lining"),
        heir.faulds(b, SKIRT, [(0.066, 0.120, 0.102), (-0.075, 0.176, 0.164), (-0.100, 0.182, 0.170)], 8),
        *foe.belt(b, 0.138, 0.120), foe.cape(b, CAPE, 0.05, 5, "cloth", "fur", 168, 296, 0.22, 0.11),
        *foe.arms(b, "under", 0.95, 5), *foe.bracers(b), *foe.fists("iron", 1.2),
        *foe.shoulder_caps([(-0.110, 0.096, 0.104), (-0.090, 0.102, 0.110), (0.010, 0.088, 0.096), (0.090, 0.026, 0.030)], ("trim", "metal", "metal"), 7),
        *foe.legs(b, wide=0.95), *foe.greaves(b), *foe.boots(b, "iron", wide=0.92, shafts=False), _partisan(),
    ]


CHARACTER = Character(body=BODY, palette=heir.COLOURS, pieces=pieces, sheets=[CAPE, SKIRT], weapon=Weapon(near=-0.98, reach=1.66, thick=0.03, edges=2, second=0.42))
