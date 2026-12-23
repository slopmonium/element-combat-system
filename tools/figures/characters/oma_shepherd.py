"""Draft: Oma, the Warden, in a thick wool cloak with a hood, layered skirts and wrapped legs, all with
woven borders."""
import numpy as np

from characters import oma_parts as oma
from characters.oma_gatekeeper import BODY, BUILD
from kit.body import standard
from kit.body.skin import SPINE
from kit.character import Character
from kit.parts import armour, cloth, figure, hoods, lanterns, legs, limbs, robes, shields, weaves
from kit.shapes.form import Form, ball
from kit.shapes.paint import rgb
from kit.shapes.piece import Piece

B = BODY.bulk
SKIRT, CAPE, MANTLE = robes.gown_sheet(B, 0.92), cloth.cape_sheet(B, 0.80), robes.mantle_sheet(B, reach=0.24)


def _worn(place):
    if place.part == "leg":
        return "under" if place.along > -0.62 else None
    if place.part == "trunk":
        return "under" if place.along < -0.03 else None
    if place.part == "arm":
        return None
    return "hide" if place.part == "hand" else "skin"


def _vest(degrees, height):
    front = abs(degrees)
    if front < 13 and height > 0.06:
        return "pale"
    return "trim" if front < 15.5 and height > 0.06 else "cloth"


def _hem(degrees):
    return -0.50 - 0.10 * (0.5 - 0.5 * np.cos(np.radians(degrees)))


def _pieces(fringe=oma.FRINGE):
    outline = standard.trunk(B)
    surface, pattern = robes.bodice(outline, _vest)
    toggles = Form()
    for side in (-1, 1):
        toggles.merge(ball(0.0250, "wood", (0.062 * side, 0.432, -0.112), (1.5, 0.62, 0.6), 8, 5), ball(0.012, "trim", (0.062 * side, 0.432, -0.126), (1, 1, 0.6), 6, 4))
    return [
        *oma.hair_and_braids(0.060, fringe), *figure.body(B, _worn, ("fist", "fist"), ease=legs.creased()),
        *robes.worn(B, surface, pattern), *armour.sleeves(B, "pale", shoulder=0.72), *armour.bracers(B), *robes.collar(),
        *robes.gown(B, SKIRT, _hem, start=180, end=540, folds=13, flare=1.10, out=0.008, emblem=weaves.diamonds(26), emblem_at=(0.5, 0.875), emblem_size=(0.5, 0.035), emblem_stuff="accent"),
        *robes.gown(B, SKIRT, lambda d: _hem(d) - 0.10, start=180, end=540, stuff="pale", inside="pale", border="accent", folds=13, flare=1.10, out=-0.008),
        *cloth.sash(B, "accent", out=0.013), *cloth.belt(B * 1.17),
        *cloth.cape(B, CAPE, None, 0.80, stuff="wool", band="accent", inside="lining", collar="wool"),
        *robes.mantle(B, MANTLE, lambda d: 0.215 - 0.05 * (0.5 - 0.5 * np.cos(np.radians(d))), start=lambda v: 10 + 24 * v**1.3, end=lambda v: 350 - 24 * v**1.3, stuff="wool", inside="wool", out=0.012, emblem=[[(x, y * 0.20) for x, y in polygon] for polygon in weaves.diamonds(26, reach=7.0)], emblem_at=(180, 0.86)),
        *hoods.lowered(B, "wool", "accent"), Piece(toggles, "torso", figure.on_trunk(B)),
        *legs.boots(B, 0.10, cuff="leather"), *legs.leg_wraps(B),
        *shields.kite(shields.cradle), *lanterns.lantern_mace(),
    ]


CHARACTER = Character(body=BODY, build=BUILD, palette=oma.colours(cloth=rgb("b97464"), under=rgb("6b4e58"), wool=rgb("ecdcc6")), pieces=_pieces, modelled_face=oma.FACE, sheets=[oma.BRAID, SKIRT, CAPE, MANTLE], weapon=oma.WEAPON)
