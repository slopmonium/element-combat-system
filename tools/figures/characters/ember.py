"""Ember, the Agitator: a smith of barricades, solid and curvy, in a split leather apron with one large
shoulder guard. Her hammer is a furnace. Hair, face, hammer and colours are in ember_parts.py."""
from characters import ember_parts as ember
from kit.body import standard
from kit.body.body import Body
from kit.body.build import Build
from kit.body.skin import SPINE
from kit.character import Character
from kit.parts import cloth, figure, hammers, legs, robes, workwear
from kit.shapes.piece import Piece

BODY = Body(bulk=1.03, size=0.97, head=1.02, shoulders=1.02, hips=1.10, thigh=1.02, shin=1.02, hand=1.05)
BUILD = Build(neck=1.0, chest=1.04, bust=1.6, waist=1.22, hips=1.18, seat=1.6, arms=1.10, forearms=1.05, thighs=1.22, calves=1.12)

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


APRON = robes.gown_sheet(BODY.bulk, 0.92)
CHARACTER = Character(body=BODY, build=BUILD, palette=ember.colours(cloth=ember.rgb("9c4c62"), under=ember.rgb("5f4f60")), pieces=lambda: _pieces(BODY.bulk, APRON),
                      modelled_face=ember.FACE, sheets=[ember.TAIL, APRON], weapon=ember.WEAPON, open_hands="l")
