"""Four builds for Ember to choose from, with the same outfit."""
from dataclasses import dataclass

from characters import ember_parts as ember
from kit.body.body import Body
from kit.body.build import Build
from kit.character import Character
from kit.parts import figure, legs


@dataclass(frozen=True)
class Shape:
    title: str
    body: Body
    build: Build
    ## How much farther out than on the first drafts her hand lies on her hip.
    hip: float = 0.0


CURVY = dict(neck=1.0, chest=1.04, bust=1.6, waist=0.98, hips=1.18, seat=1.6, arms=1.10, forearms=1.05, thighs=1.22, calves=1.12)
CURVY_BODY = Body(bulk=1.03, size=0.97, head=1.02, shoulders=1.02, hips=1.10, thigh=1.02, shin=1.02, hand=1.05)
SHAPES = {
    "wiry": Shape("1  Wiry", Body(bulk=0.96, size=0.98, head=1.0, shoulders=1.00, hips=0.96, thigh=1.06, shin=1.08, hand=1.04),
                  Build(neck=0.94, chest=0.95, bust=0.7, waist=0.94, hips=0.93, seat=0.8, arms=0.94, forearms=0.98, thighs=0.90, calves=0.95), -0.010),
    "athletic": Shape("2  Athletic", Body(bulk=1.03, size=1.0, head=0.99, shoulders=1.12, hips=1.0, thigh=1.04, shin=1.04, hand=1.08),
                      Build(neck=1.12, chest=1.07, bust=1.0, waist=0.96, hips=1.02, seat=1.15, arms=1.24, forearms=1.20, thighs=1.12, calves=1.14), 0.004),
    "curvy": Shape("3  Curvy", CURVY_BODY, Build(**CURVY), 0.022),
    "sturdy": Shape("3b  Curvy, wider waist", CURVY_BODY, Build(**CURVY | dict(waist=1.22)), 0.022),
    "powerful": Shape("4  Powerful", Body(bulk=1.10, size=1.05, head=0.95, shoulders=1.15, hips=1.08, thigh=1.02, shin=1.02, hand=1.12),
                      Build(neck=1.28, chest=1.14, bust=1.2, waist=1.20, hips=1.12, seat=1.3, arms=1.42, forearms=1.36, thighs=1.28, calves=1.26), 0.034),
}


def bare(body, build):
    """Only the body, in a plain suit, to judge its shape."""
    def worn(place):
        if place.part == "leg":
            return "under" if place.along > -0.80 else None
        return "under" if place.part == "trunk" and place.along < 0.385 else "skin"
    return Character(body=body, build=build, palette=ember.colours(cloth=ember.rgb("9c4c62"), under=ember.rgb("7d6f86")), modelled_face=ember.FACE, sheets=[ember.TAIL], open_hands=True,
                     pieces=lambda: [*ember.hair_and_tie(), *figure.body(body.bulk, worn, ("open", "open")), *legs.boots(body.bulk, 0.10)])
