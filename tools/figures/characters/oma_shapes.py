"""Four builds for Oma to choose from, with the same outfit."""
from dataclasses import dataclass

from characters import oma_parts as oma
from kit.body.body import Body
from kit.body.build import Build
from kit.character import Character
from kit.parts import figure, legs
from kit.shapes.paint import rgb


@dataclass(frozen=True)
class Shape:
    title: str
    body: Body
    build: Build


SHAPES = {
    "slender": Shape("1  Slender", Body(bulk=0.95, size=1.01, head=0.98, shoulders=1.0, thigh=1.04, shin=1.05, hand=1.0),
                     Build(neck=0.95, chest=0.97, bust=0.9, waist=0.95, hips=0.98, seat=1.0, arms=0.97, forearms=1.0, thighs=0.97, calves=1.0)),
    "soft": Shape("2  Soft", Body(bulk=1.04, size=0.98, head=1.02, shoulders=0.98, hips=1.08, hand=1.02),
                  Build(neck=1.02, chest=1.08, bust=1.55, waist=1.34, hips=1.20, seat=1.5, arms=1.18, forearms=1.10, thighs=1.24, calves=1.14)),
    "sturdy": Shape("3  Sturdy", Body(bulk=1.07, size=1.0, head=1.0, shoulders=1.10, hips=1.02, thigh=1.01, shin=1.01, hand=1.08),
                    Build(neck=1.12, chest=1.10, bust=1.2, waist=1.18, hips=1.08, seat=1.25, arms=1.28, forearms=1.24, thighs=1.18, calves=1.18)),
    "towering": Shape("4  Towering", Body(bulk=1.11, size=1.06, head=0.98, shoulders=1.14, hips=1.06, thigh=1.03, shin=1.03, hand=1.12),
                      Build(neck=1.24, chest=1.14, bust=1.4, waist=1.24, hips=1.14, seat=1.35, arms=1.38, forearms=1.32, thighs=1.28, calves=1.24)),
}


def bare(body, build):
    """Only the body, in a plain suit, to judge its shape."""
    def worn(place):
        if place.part == "leg":
            return "under" if place.along > -0.80 else None
        return "under" if place.part == "trunk" and place.along < 0.385 else "skin"
    return Character(body=body, build=build, palette=oma.colours(cloth=rgb("b97464"), under=rgb("7d6f86")), modelled_face=oma.FACE, sheets=[oma.BRAID], open_hands=True,
                     pieces=lambda: [*oma.hair_and_braids(), *figure.body(body.bulk, worn, ("open", "open")), *legs.boots(body.bulk, 0.10)])
