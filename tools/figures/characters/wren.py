"""Wren, the Courier: a young man who rides the wind, in a short jacket with a very long scarf and a
cape like two wings. Hair, face, spear and colours are in wren_parts.py."""
from characters import wren_parts as wren
from kit.body import standard
from kit.body.body import Body
from kit.body.build import Build
from kit.character import Character
from kit.parts import cloth, figure, goggles, hands, jackets, legs, robes, scarves, wings
from kit.shapes.paint import rgb

BODY = Body(bulk=0.98, size=1.02, head=0.98, shoulders=1.12, hips=0.88, thigh=1.03, shin=1.04, hand=1.06, foot=1.05)
BUILD = Build(neck=1.12, chest=1.05, bust=0.35, waist=1.12, hips=0.96, seat=0.72, arms=1.08, forearms=1.08, thighs=0.98, calves=1.02)
BULK = BODY.bulk
CAPE, SCARF, RIBBON = wings.wing_sheet(BULK), scarves.tails_sheet(BULK), wren.ribbon_sheet(BULK)


def _worn(place):
    """What the body is dressed in, or None where nobody sees it."""
    if place.part == "leg":
        return "under" if place.along > -0.66 else None
    if place.part == "trunk":
        return "under" if place.along < 0.02 else None
    if place.part == "arm":
        return "hide" if place.along < -0.42 else None
    return "hide" if place.part == "hand" else "skin"


def _pieces():
    outline = standard.trunk(BULK)
    surface, pattern = robes.bodice(outline, "navy", out=0.006)
    return [
        wren.windswept(), *goggles.goggles(0.204, 0.150, 19.0, 0.036, 0.029), *figure.body(BULK, _worn, ("fist", "fist"), ease=legs.loose()),
        *robes.worn(BULK, surface, pattern), *jackets.cropped(outline, BULK), *cloth.belt(BULK * 1.02),
        *wings.wings(BULK, CAPE), *scarves.streaming(SCARF), *hands.cuffs(BULK, "hide"),
        *legs.boots(BULK, 0.25, stuff="hide", cuff="trim"), *legs.boot_straps(BULK, heights=(-0.21, -0.30)), *wren.spear(RIBBON),
    ]


CHARACTER = Character(body=BODY, build=BUILD, palette=wren.colours(cloth=rgb("efe4d0"), under=rgb("565f80")), pieces=_pieces,
                      modelled_face=wren.FACE, sheets=[CAPE, SCARF, RIBBON], weapon=wren.WEAPON)
