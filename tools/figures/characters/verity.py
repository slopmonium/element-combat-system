"""Verity: a knight with her hair up, in plate and a long cape, with a greatsword."""
from characters import verity_hair
from kit.body import standard
from kit.body.body import Body
from kit.body.weapon import Weapon
from kit.character import Character
from kit.face.look import FaceLook, FacePaint
from kit.parts import armour, cloth, figure, hands, legs, weapons
from kit.shapes.paint import palette, rgb
from settings import TINTED

BULK = 1.05
CAPE, SKIRT = cloth.cape_sheet(BULK), cloth.skirt_sheet(BULK)
## The crown of src/visuals/emblem/emblem_glyph.gd, y up.
CROWN = [
    [(-0.72, -0.42), (-0.92, 0.42), (-0.44, 0.02), (0.0, 0.78), (0.44, 0.02), (0.92, 0.42), (0.72, -0.42)],
    [(-0.72, -0.54), (0.72, -0.54), (0.72, -0.78), (-0.72, -0.78)],
]


def _worn(place):
    """What the body is dressed in, or None where nobody sees it."""
    if place.part == "leg":
        return "under"
    if place.part == "trunk":
        return "under" if place.along < 0 else None
    if place.part == "arm":
        return "leather" if place.along < -0.42 else None
    return "leather" if place.part == "hand" else "skin"


def pieces():
    outline = standard.trunk(BULK)
    return [
        *verity_hair.pieces(), *figure.body(BULK, _worn, ease=legs.creased()), *hands.gauntlets(BULK),
        *armour.breastplate(outline), *armour.gorget(), *armour.pauldrons(crest=True), *armour.sleeves(BULK), *armour.elbows(BULK), *armour.bracers(BULK),
        *legs.leg_plates(BULK), *legs.sabatons(BULK),
        *cloth.shirt(outline), *cloth.belt(BULK), *cloth.skirt(BULK, SKIRT), *cloth.tassets(BULK, SKIRT), *cloth.tabard(BULK, SKIRT, CROWN),
        *cloth.cape(BULK, CAPE, CROWN), *weapons.greatsword(),
    ]


CHARACTER = Character(
    body=Body(bulk=BULK),
    palette=palette(skin=rgb("e8b594"), hair=rgb("5c4c74"), cloth=rgb("4c5690"), under=rgb("3a3a5c"), metal=rgb("e4e6f0"), trim=rgb("d9ac55"), **TINTED),
    pieces=pieces,
    modelled_face=FaceLook(FacePaint(skin=rgb("e8b594"), eyes=rgb("c98a2e"))),
    sheets=[CAPE, SKIRT, verity_hair.RIBBONS],
    weapon=Weapon(near=0.20, reach=1.38, thick=0.03, edges=2),
    # The second slash of the combo starts where the first can be cut short.
    follow_ups={"slash_left": ("slash_right", 29)},
)
