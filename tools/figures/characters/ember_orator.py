"""Ember, first draft: a street orator with her jacket off one shoulder and a torn banner for a skirt."""
from characters import ember_parts as ember
from kit.body import standard
from kit.character import Character
from kit.parts import banners, cloth, hammers, hands, head, jackets, legs, robes

B = ember.BODY.bulk
BANNER = robes.gown_sheet(B, 0.92)
EDGE = banners.torn(robes.falling_to([(0, -0.40), (60, -0.34), (96, -0.34), (150, -0.52), (215, -0.64), (280, -0.62), (330, -0.47)]), 23, 0.13, seed=5)


def pieces():
    outline = standard.trunk(B)
    return [
        *head.neck(), *ember.hair_and_tie(), *robes.arms(B), *hands.hands(B, "leather"), *hands.cuffs(B * 0.80, border="accent"),
        *jackets.wraps(outline), *jackets.slipped(outline, B),
        *cloth.sash(B, "leather"), *cloth.belt(B),
        *robes.gown(B, BANNER, EDGE, start=lambda v: 88 + 20 * v**1.3, end=lambda v: 356 - 34 * v**1.2, stuff="accent", border="char", folds=10, out=0.004, flare=1.06, emblem=ember.TORCH, emblem_stuff="trim", emblem_at=(0.62, 0.60), emblem_size=(0.165, 0.20), columns=131),
        *banners.tied(B, BANNER), *legs.trousers(B), *legs.boots(B, 0.33, cuff="accent"), *legs.boot_straps(B), *legs.toe_caps(B), *hammers.furnace_hammer(),
    ]


CHARACTER = Character(body=ember.BODY, palette=ember.colours(cloth=ember.rgb("9c4c62"), under=ember.rgb("5f4f60"), char=ember.rgb("6a3a34")),
                      pieces=pieces, modelled_face=ember.FACE, sheets=[ember.TAIL, BANNER], weapon=ember.WEAPON)
