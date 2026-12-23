"""Oma, the Warden, in a thick wool cloak with a hood, layered skirts and wrapped legs, all with woven
borders. Hair, face and colours are in oma_parts.py."""
import numpy as np

from characters import oma_parts as oma
from kit.body import standard
from kit.body.body import Body
from kit.body.build import Build
from kit.body.skin import SPINE
from kit.character import Character
from kit.parts import armour, cloth, figure, hoods, lanterns, legs, limbs, robes, shields, weaves
from kit.shapes.form import Form, ball
from kit.shapes.paint import rgb
from kit.shapes.piece import Piece

BODY = Body(bulk=1.05, size=1.0, head=1.0, shoulders=1.04, hand=1.03)
BUILD = Build(chest=1.05, bust=1.15, waist=1.12, hips=1.08, arms=1.10, thighs=1.10)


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


def _pieces(bulk, skirt, cape, mantle):
    outline = standard.trunk(bulk)
    surface, pattern = robes.bodice(outline, _vest)
    toggles = Form()
    for side in (-1, 1):
        toggles.merge(ball(0.0250, "wood", (0.062 * side, 0.432, -0.112), (1.5, 0.62, 0.6), 8, 5), ball(0.012, "trim", (0.062 * side, 0.432, -0.126), (1, 1, 0.6), 6, 4))
    return [
        *oma.hair_and_braids(0.060), *figure.body(bulk, _worn, ("fist", "fist"), ease=legs.creased()),
        *robes.worn(bulk, surface, pattern), *armour.sleeves(bulk, "pale", shoulder=0.72), *armour.bracers(bulk), *robes.collar(),
        *robes.gown(bulk, skirt, _hem, start=180, end=540, folds=13, flare=1.10, out=0.008, emblem=weaves.diamonds(26), emblem_at=(0.5, 0.875), emblem_size=(0.5, 0.035), emblem_stuff="accent"),
        *robes.gown(bulk, skirt, lambda d: _hem(d) - 0.10, start=180, end=540, stuff="pale", inside="pale", border="accent", folds=13, flare=1.10, out=-0.008),
        *cloth.sash(bulk, "accent", out=0.013), *cloth.belt(bulk * 1.17),
        *cloth.cape(bulk, cape, None, 0.80, stuff="wool", band="accent", inside="lining", collar="wool"),
        *robes.mantle(bulk, mantle, lambda d: 0.215 - 0.05 * (0.5 - 0.5 * np.cos(np.radians(d))), start=lambda v: 10 + 24 * v**1.3, end=lambda v: 350 - 24 * v**1.3, stuff="wool", inside="wool", out=0.012, emblem=[[(x, y * 0.20) for x, y in polygon] for polygon in weaves.diamonds(26, reach=7.0)], emblem_at=(180, 0.86)),
        *hoods.lowered(bulk, "wool", "accent"), Piece(toggles, "torso", figure.on_trunk(bulk)),
        *legs.boots(bulk, 0.10, cuff="leather"), *legs.leg_wraps(bulk),
        *shields.kite(shields.cradle), *lanterns.lantern_mace(),
    ]


def dressed(body, build):
    """In her outfit, with any build."""
    bulk = body.bulk
    skirt, cape, mantle = robes.gown_sheet(bulk, 0.92), cloth.cape_sheet(bulk, 0.80), robes.mantle_sheet(bulk, reach=0.24)
    return Character(body=body, build=build, palette=oma.colours(cloth=rgb("b97464"), under=rgb("6b4e58"), wool=rgb("ecdcc6")), pieces=lambda: _pieces(bulk, skirt, cape, mantle),
                     modelled_face=oma.FACE, sheets=[oma.BRAID, skirt, cape, mantle], weapon=oma.WEAPON)


CHARACTER = dressed(BODY, BUILD)
