"""Ember, second draft: a smith of barricades in a split leather apron, with one large shoulder guard."""
from characters import ember_parts as ember
from kit.body import standard
from kit.body.build import Build
from kit.body.skin import SPINE
from kit.character import Character
from kit.parts import cloth, figure, hammers, legs, robes, workwear
from kit.shapes.piece import Piece

TAILS = [ # degrees at the top and at the hem, half its width, its end, how far out
    (180, 180, 22, -0.36, 0.000), (138, 145, 24, -0.66, 0.006), (222, 215, 24, -0.60, 0.006),
    (82, 90, 27, -0.27, 0.012), (278, 270, 27, -0.31, 0.012), (27, 36, 23, -0.60, 0.018), (333, 324, 23, -0.48, 0.018)]


def _worn(place):
    """What the body is dressed in, or None where nobody sees it."""
    if place.part == "leg":
        return "under" if place.along > -0.62 else None
    if place.part == "trunk":
        return "under" if place.along < -0.03 else None
    if place.part == "arm":
        return "hide" if place.along < -0.44 else "skin" if place.along < -0.19 else None
    return "hide" if place.part == "hand" else "skin"


def _pieces(bulk, apron):
    outline = standard.trunk(bulk)
    surface, pattern = robes.bodice(outline, "cloth", out=0.010)
    return [
        *ember.hair_and_tie(), *figure.body(bulk, _worn, ("fist", "open"), ease=legs.creased(), borders={"arm": (-0.44,)}), *workwear.work_gloves(bulk),
        *robes.worn(bulk, surface, pattern), *cloth.scarf(), *workwear.rolled_sleeves(bulk), *workwear.bib(outline, bulk), *workwear.shoulder_guard(1.08),
        *cloth.sash(bulk, "leather", out=0.012), *cloth.belt(bulk * 1.10), *workwear.tails(bulk, apron, TAILS), Piece(workwear.tongs(), "hips", SPINE),
        *legs.boots(bulk, 0.30, cuff="trim"), *legs.shin_guards(bulk), *legs.toe_caps(bulk, "iron"), *hammers.furnace_hammer(),
    ]


def dressed(body, build=Build()):
    """Her, with this body. What she wears goes along."""
    apron = robes.gown_sheet(body.bulk, 0.92)
    return Character(body=body, build=build, palette=ember.colours(cloth=ember.rgb("9c4c62"), under=ember.rgb("5f4f60")), pieces=lambda: _pieces(body.bulk, apron),
                     modelled_face=ember.FACE, sheets=[ember.TAIL, apron], weapon=ember.WEAPON, open_hands="l")


CHARACTER = dressed(ember.BODY)
