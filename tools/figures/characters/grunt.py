"""The Partisan: a masked brawler in a pointed hood and a ragged tunic, with a club too large for one."""
import numpy as np

from characters import foe_parts as foe
from kit.body.body import Body
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.paint import palette, rgb
from settings import TINTED

BODY = Body(bulk=1.0, size=1.0)
SKIRT = foe.skirt_sheet(BODY.bulk, [(0.02, 0.150, 0.125), (-0.16, 0.190, 0.170), (-0.36, 0.225, 0.215)])
EYE = [(0.020, 0.124), (0.084, 0.154), (0.076, 0.124), (0.038, 0.107)]
SOCKET = [(0.010, 0.126), (0.096, 0.172), (0.088, 0.112), (0.038, 0.092)]


def _club():
    wood = foe.shaft([(-0.10, 0.014), (-0.08, 0.026), (0.16, 0.021), (0.36, 0.050), (0.62, 0.092), (0.74, 0.078), (0.79, 0.030)], ("trim", "leather", "wood", "wood", "wood", "wood"), 7)
    bands = [foe.shaft([(at - 0.022, wide), (at + 0.022, wide + 0.004)], stuff, 7, (False, False)) for at, wide, stuff in ((0.40, 0.064, "metal"), (0.56, 0.090, "accent"))]
    spikes = []
    for number in range(8):
        angle = np.pi / 4 * number
        way = np.array([np.cos(angle), np.sin(angle), 0.0])
        at = 0.50 if number % 2 else 0.67
        spikes.append(foe.spike(way * (0.070 if number % 2 else 0.080) + (0, 0, -at), way, 0.085, 0.024))
    return foe.held(wood, *bands, *spikes)


def pieces():
    b = BODY.bulk
    return [
        foe.skull(),
        foe.hood([(-0.125, 0.235, 0.195, 0.004, 14), (-0.050, 0.135, 0.150, 0.004, 26), (0.050, 0.152, 0.176, 0.000, 42), (0.170, 0.170, 0.196, 0.004, 45), (0.290, 0.130, 0.168, 0.012, 42), (0.375, 0.066, 0.100, 0.045, 32), (0.405, 0.040, 0.045, 0.140, 20), (0.360, 0.030, 0.026, 0.215, 20), (0.290, 0.003, 0.003, 0.250, 20)], columns=9),
        foe.mask([(0.000, 0.034, 0.132, 0.112), (0.050, 0.076, 0.150, 0.098), (0.130, 0.108, 0.158, 0.090), (0.205, 0.106, 0.156, 0.098), (0.290, 0.060, 0.128, 0.108)],
                 [("inner", SOCKET), ("glow", EYE), ("accent", [(0.0, 0.185), (0.020, 0.222), (0.0, 0.282), (-0.020, 0.222)]), ("inner", [(0.022, 0.028), (0.034, 0.078), (0.046, 0.074), (0.036, 0.028)])]),
        foe.trunk(b, [(-0.06, 0.142, 0.118), (0.07, 0.124, 0.104), (0.21, 0.138, 0.114), (0.34, 0.168, 0.124), (0.43, 0.130, 0.094)], "cloth"),
        foe.strap(b, (-52, 0.115), (38, 0.40)),
        foe.skirt(b, SKIRT, [(0.075, 0.122, 0.102), (-0.10, 0.176, 0.156), (-0.27, 0.212, 0.200), (-0.33, 0.224, 0.214)], ("cloth", "cloth", "accent"), 12, 0.05),
        *foe.belt(b, 0.146, 0.124),
        *foe.arms(b, ("cloth", "cloth", "under", "under", "leather", "leather"), 1.08), *foe.fists(size=1.2),
        *foe.shoulder_caps([(-0.105, 0.098, 0.108), (-0.080, 0.100, 0.110), (0.020, 0.078, 0.086), (0.066, 0.030, 0.034)], ("trim", "cloth", "cloth"), 7, "soft"),
        *foe.legs(b), *foe.boots(b, wide=1.12), _club(),
    ]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("3a2a26"), cloth=rgb("6a6478"), under=rgb("3a3644"), metal=rgb("cfc8bc"), bone=rgb("e4dccc"), trim=rgb("c9a25a"), wood=rgb("6b4a3a"), inner=rgb("1d1a24"), **TINTED),
    pieces=pieces, sheets=[SKIRT], weapon=Weapon(near=0.20, reach=0.80, thick=0.05, edges=2),
)
