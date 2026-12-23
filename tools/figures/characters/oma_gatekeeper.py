"""Draft: Oma, the Warden, in a long quilted coat with a fur collar, one arm in plates behind the shield."""
import numpy as np

from characters import oma_parts as oma
from kit.body import standard
from kit.body.body import Body
from kit.body.build import Build
from kit.body.skin import SPINE, TORSO
from kit.character import Character
from kit.parts import armour, cloth, coats, figure, furs, lanterns, legs, robes, shields, trinkets
from kit.shapes.form import Form
from kit.shapes.paint import rgb
from kit.shapes.piece import Piece

BODY = Body(bulk=1.05, size=1.0, head=1.0, shoulders=1.04, hand=1.03)
BUILD = Build(chest=1.05, bust=1.15, waist=1.12, hips=1.08, arms=1.10, thighs=1.10)
B = BODY.bulk
COAT = robes.gown_sheet(B, 0.92)


def _worn(place):
    if place.part == "leg":
        return "under" if place.along > -0.62 else None
    if place.part == "trunk":
        return "under" if place.along < -0.03 else None
    if place.part == "arm":
        return None
    return "hide" if place.part == "hand" else "skin"


def _collar():
    path = [(0.070, 0.330, -0.150), (0.106, 0.395, -0.124), (0.136, 0.452, -0.056), (0.126, 0.482, 0.030), (0.066, 0.494, 0.092), (0.0, 0.496, 0.108), (-0.066, 0.494, 0.092), (-0.126, 0.482, 0.030), (-0.136, 0.452, -0.056), (-0.106, 0.395, -0.124), (-0.070, 0.330, -0.150)]
    middle = np.array([0, 0.43, 0.0])
    form = furs.roll(path, np.array([0.022, 0.034, 0.040, 0.044, 0.046, 0.046, 0.046, 0.044, 0.040, 0.034, 0.022]), lambda p: (p - middle) * (1, 0.3, 1) + (0, 0.05, 0), lambda _p: (0, -1, 0), 42, long=1.5)
    return Piece(form, "torso", TORSO)


def _pieces():
    outline = standard.trunk(B)
    left = lambda pieces: pieces[len(pieces) // 2:]
    keys = trinkets.chain([(0.100, 0.080, -0.115), (0.135, 0.020, -0.120), (0.165, 0.050, -0.070)]).merge(trinkets.key((0.138, 0.024, -0.125), 0.135, (0.6, 0, -1)), trinkets.key((0.150, 0.026, -0.108), 0.105, (1, 0, -0.5), "metal"))
    return [
        *oma.hair_and_braids(), *figure.body(B, _worn, ("fist", "fist"), ease=legs.creased()),
        *coats.quilted(outline, B), *coats.padded_sleeves(B), *furs.cuffs(B)[:1], *robes.collar(), _collar(),
        *left(armour.pauldrons(1.02)), *left(armour.elbows(B)), *left(armour.bracers(B)),
        *robes.gown(B, COAT, lambda d: -0.55 - 0.08 * (0.5 - 0.5 * np.cos(np.radians(d))), start=lambda v: 4 + 20 * v, end=lambda v: 362 - 16 * v, band="accent", folds=22, flare=1.02, out=0.010, columns=67, shade=coats.quilted_shade(22)),
        *cloth.sash(B, "accent", out=0.013), *cloth.belt(B * 1.19), Piece(keys, "hips", SPINE),
        *legs.boots(B, 0.29, cuff="trim"), *legs.boot_straps(B), *furs.tops(B),
        *shields.kite(shields.cradle), *lanterns.lantern_mace(),
    ]


CHARACTER = Character(body=BODY, build=BUILD, palette=oma.colours(cloth=rgb("c47f68"), under=rgb("6b4e58")), pieces=_pieces, modelled_face=oma.FACE, sheets=[oma.BRAID, COAT], weapon=oma.WEAPON)
