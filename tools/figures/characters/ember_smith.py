"""Ember, second draft: a smith of barricades in a split leather apron, with one large shoulder guard."""
from characters import ember_parts as ember
from kit.body import standard
from kit.body.skin import SPINE
from kit.character import Character
from kit.parts import cloth, hammers, hands, head, legs, robes, workwear
from kit.shapes.piece import Piece

B = ember.BODY.bulk
APRON = robes.gown_sheet(B, 0.92)
TAILS = [ # degrees at the top and at the hem, half its width, its end, how far out
    (180, 180, 22, -0.36, 0.000), (138, 145, 24, -0.66, 0.006), (222, 215, 24, -0.60, 0.006),
    (82, 90, 27, -0.27, 0.012), (278, 270, 27, -0.31, 0.012), (27, 36, 23, -0.60, 0.018), (333, 324, 23, -0.48, 0.018)]


def pieces():
    outline = standard.trunk(B)
    surface, pattern = robes.bodice(outline, "cloth", out=0.010)
    return [
        *head.neck(), *ember.hair_and_tie(), *hands.hands(B, "hide"), *workwear.work_gloves(B),
        *robes.worn(surface, pattern), *cloth.scarf(), *workwear.rolled_sleeves(B), *workwear.bib(outline), *workwear.shoulder_guard(1.08),
        *cloth.sash(B, "leather", out=0.012), *cloth.belt(B * 1.10), *workwear.tails(B, APRON, TAILS), Piece(workwear.tongs(), "hips", SPINE),
        *legs.trousers(B), *legs.boots(B, 0.30, cuff="trim"), *legs.shin_guards(B), *legs.toe_caps(B, "iron"), *hammers.furnace_hammer(),
    ]


CHARACTER = Character(body=ember.BODY, palette=ember.colours(cloth=ember.rgb("9c4c62"), under=ember.rgb("5f4f60")),
                      pieces=pieces, modelled_face=ember.FACE, sheets=[ember.TAIL, APRON], weapon=ember.WEAPON)
