"""Rusk, the Hunter: a tall, lanky woman under the skin of a wolf, with claws of bone on her hands.
Mane, face and colours are in rusk_parts.py."""
import numpy as np

from characters import rusk_parts as rusk
from kit.body import standard
from kit.body.body import Body
from kit.body.build import Build
from kit.character import Character
from kit.parts import claws, cloth, figure, jackets, legs, limbs, pelts, workwear, wrappings
from kit.shapes.paint import rgb
from kit.shapes.piece import Piece, pair

BODY = Body(bulk=0.95, size=1.05, head=0.94, shoulders=1.04, hips=0.95, thigh=1.08, shin=1.09, upper_arm=1.08, forearm=1.10, hand=1.10, foot=1.04)
BUILD = Build(neck=1.02, chest=0.98, bust=1.05, waist=0.98, hips=0.98, seat=0.92, arms=0.96, forearms=0.98, thighs=0.94, calves=0.94)
BULK, HEM, LONG = BODY.bulk, -0.545, 0.64
PELT = pelts.pelt_sheet(BULK, LONG)


def _worn(place):
    """What the body is dressed in, or None where nobody sees it."""
    if place.part == "leg":
        if place.along < -0.80:
            return None
        return "skin" if place.along < HEM else "under"
    if place.part == "trunk":
        return "under" if place.along < 0.02 else "skin" if place.along > 0.27 else None
    return "skin"


def _ease(part, degrees, place):
    """Wide trousers, but nothing over the skin below their hem."""
    room = legs.loose(0.024, HEM - 0.09)(part, degrees, place)
    return np.where(np.asarray(place) < HEM, 0.0, room) if part == "leg" else room


def _pieces():
    outline = standard.trunk(BULK)
    return [
        *rusk.mane(), *pelts.wolf_hood(), *figure.body(BULK, _worn, ("open", "open"), ease=_ease),
        *jackets.wraps(outline, BULK, stuff="cloth"), *cloth.belt(BULK * 1.01),
        *pair(Piece(wrappings.torn_hem(BULK, HEM), "leg_r", limbs.along_leg(BULK))),
        Piece(wrappings.tears(BULK, [(-8, -0.30, 26), (14, -0.345, 20)]), "leg_r", limbs.along_leg(BULK)), Piece(wrappings.tears(BULK, [(20, -0.43, 24)]), "leg_r", limbs.along_leg(BULK)).mirrored(),
        *pelts.pelt(BULK, PELT, LONG), *pelts.forelegs(BULK),
        *wrappings.arm_wraps(BULK), *workwear.work_gloves(BULK * 0.86, "leather", "hide", "pale"), *claws.bone_claws(),
        *legs.leg_wraps(BULK, top=-0.200), *legs.boots(BULK, 0.10, stuff="hide", cuff="leather"),
    ]


CHARACTER = Character(body=BODY, build=BUILD, palette=rusk.colours(cloth=rgb("8f9673"), under=rgb("7b6a60")), pieces=_pieces,
                      modelled_face=rusk.FACE, sheets=[rusk.MANE, PELT], open_hands=True)
