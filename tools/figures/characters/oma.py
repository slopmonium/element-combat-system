"""Oma, the Warden, in a thick wool cloak with a hood, layered skirts and wrapped legs, all with woven
borders. Hair, face and colours are in oma_parts.py."""
import numpy as np

from characters import oma_parts as oma
from kit.body import standard
from kit.body.body import Body
from kit.body.build import Build
from kit.body.skin import SPINE
from kit.character import Character
from kit.parts import armour, cloth, figure, hoods, lanterns, legs, robes, shields, weaves
from kit.shapes.form import Form, ball
from kit.shapes.paint import rgb
from kit.shapes.piece import Piece

BODY = Body(bulk=1.07, size=1.0, head=1.0, shoulders=1.10, hips=1.02, thigh=1.01, shin=1.01, hand=1.08)
BUILD = Build(neck=1.12, chest=1.10, bust=1.2, waist=1.18, hips=1.08, seat=1.25, arms=1.28, forearms=1.24, thighs=0.96, calves=1.12)
BULK = BODY.bulk
SKIRT, CAPE, MANTLE = robes.gown_sheet(BULK, 0.92), cloth.cape_sheet(BULK, 0.80), robes.mantle_sheet(BULK, reach=0.24)


def _worn(place):
    """What the body is dressed in, or None where nobody sees it. The skirt always covers the
    thighs, and could not lie on them quite closely enough."""
    if place.part == "leg":
        return "under" if -0.36 > place.along > -0.62 else None
    if place.part in ("trunk", "arm"):
        return None
    return "hide" if place.part == "hand" else "skin"


def _vest(degrees, height):
    front = abs(degrees)
    if front < 13 and height > 0.06:
        return "pale"
    return "trim" if front < 15.5 and height > 0.06 else "cloth"


def _hem(degrees):
    return -0.50 - 0.10 * (0.5 - 0.5 * np.cos(np.radians(degrees)))


def _pieces():
    outline = standard.trunk(BULK)
    surface, pattern = robes.bodice(outline, _vest)
    toggles = Form()
    for side in (-1, 1):
        toggles.merge(ball(0.0250, "wood", (0.062 * side, 0.432, -0.112), (1.5, 0.62, 0.6), 8, 5), ball(0.012, "trim", (0.062 * side, 0.432, -0.126), (1, 1, 0.6), 6, 4))
    return [
        *oma.hair_and_braids(), *figure.body(BULK, _worn, ("fist", "fist"), ease=legs.creased()),
        *robes.worn(BULK, surface, pattern), *armour.sleeves(BULK, "pale", shoulder=0.52), *armour.bracers(BULK), *robes.collar(),
        *robes.gown(BULK, SKIRT, _hem, start=180, end=540, folds=13, flare=1.10, out=0.012, emblem=weaves.diamonds(26), emblem_at=(0.5, 0.875), emblem_size=(0.5, 0.035), emblem_stuff="accent"),
        *robes.gown(BULK, SKIRT, lambda d: _hem(d) - 0.10, start=180, end=540, stuff="pale", inside="pale", border="accent", folds=13, flare=1.10, out=-0.016),
        *cloth.sash(BULK, "accent", out=0.013), *cloth.belt(BULK * 1.17),
        *cloth.cape(BULK, CAPE, None, 0.80, stuff="wool", band="accent", inside="lining", collar="wool"),
        *robes.mantle(BULK, MANTLE, lambda d: 0.215 - 0.05 * (0.5 - 0.5 * np.cos(np.radians(d))), start=lambda v: 10 + 24 * v**1.3, end=lambda v: 350 - 24 * v**1.3, stuff="wool", inside="wool", out=0.012, emblem=[[(x, y * 0.20) for x, y in polygon] for polygon in weaves.diamonds(26, reach=7.0)], emblem_at=(180, 0.86)),
        *hoods.lowered(BULK, "wool", "accent", full=0.45), Piece(toggles, "torso", figure.on_trunk(BULK)),
        *legs.boots(BULK, 0.10, cuff="leather"), *legs.leg_wraps(BULK),
        *shields.kite(shields.cradle), *lanterns.lantern_mace(butt=0.105),
    ]


CHARACTER = Character(body=BODY, build=BUILD, palette=oma.colours(cloth=rgb("b97464"), under=rgb("6b4e58"), wool=rgb("ecdcc6"), lining=rgb("a8707e")), pieces=_pieces,
                      modelled_face=oma.FACE, sheets=[oma.BRAID, SKIRT, CAPE, MANTLE], weapon=oma.WEAPON, strapped=True)
