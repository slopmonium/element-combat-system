"""Ember, first draft: a street orator with her jacket off one shoulder and a torn banner for a skirt."""
from characters import ember_parts as ember
from kit.body import standard
from kit.character import Character
from kit.parts import banners, cloth, figure, hammers, hands, jackets, legs, robes

B = ember.BODY.bulk
BANNER = robes.gown_sheet(B, 0.92)
EDGE = banners.torn(robes.falling_to([(0, -0.40), (60, -0.34), (96, -0.34), (150, -0.52), (215, -0.64), (280, -0.62), (330, -0.47)]), 23, 0.13, seed=5)


def _worn(place):
    """What the body is dressed in, or None where nobody sees it."""
    if place.part == "leg":
        return "under" if place.along > -0.66 else None
    if place.part == "trunk":
        return "under" if place.along < -0.03 else None if place.along < 0.24 else "skin"
    if place.part == "arm":
        return "leather" if place.along < -0.44 else None if -0.38 < place.along < -0.17 else "skin"
    return "leather" if place.part == "hand" else "skin"


def pieces():
    outline = standard.trunk(B)
    return [
        *ember.hair_and_tie(), *figure.body(B, _worn, ("fist", "open"), ease=legs.creased(), borders={"arm": (-0.44,)}), *hands.cuffs(B * 0.80, border="accent"),
        *jackets.wraps(outline, B), *jackets.slipped(outline, B),
        *cloth.sash(B, "leather"), *cloth.belt(B),
        *robes.gown(B, BANNER, EDGE, start=lambda v: 88 + 20 * v**1.3, end=lambda v: 356 - 34 * v**1.2, stuff="accent", border="char", folds=10, out=0.004, flare=1.06, emblem=ember.TORCH, emblem_stuff="trim", emblem_at=(0.62, 0.60), emblem_size=(0.165, 0.20), columns=131),
        *banners.tied(B, BANNER), *legs.boots(B, 0.33, cuff="accent"), *legs.boot_straps(B), *legs.toe_caps(B), *hammers.furnace_hammer(),
    ]


CHARACTER = Character(body=ember.BODY, palette=ember.colours(cloth=ember.rgb("9c4c62"), under=ember.rgb("5f4f60"), char=ember.rgb("6a3a34")),
                      pieces=pieces, modelled_face=ember.FACE, sheets=[ember.TAIL, BANNER], weapon=ember.WEAPON, open_hands="l")
