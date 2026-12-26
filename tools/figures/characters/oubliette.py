"""The Oubliette: a prison cell that walks, and what is locked up in it. This is who is left once the cage breaks: a
lean, charred body with fire between its ribs, arms that have grown too long, and the manacles still on. The cage
itself is in oubliette_cage.py."""
import numpy as np

from characters import foe_parts as foe
from characters import oubliette_cage as cage
from characters.ember_parts import FIRE
from kit.body.body import Body
from kit.body.skin import HAND, HEAD, NECK, SPINE
from kit.body.weapon import Weapon
from kit.character import Character
from kit.shapes.form import Form
from kit.shapes.paint import palette, rgb
from kit.shapes.piece import Piece, pair
from settings import TINTED

BODY = Body(bulk=1.25, size=1.0, head=1.08, neck=0.55, shoulders=cage.SHOULDERS, hips=cage.HIPS, upper_arm=1.10, forearm=1.22, hand=1.20, thigh=0.88, shin=0.90, foot=1.1)

EYE = [(0.016, 0.128), (0.080, 0.176), (0.084, 0.140), (0.044, 0.112)]
MAW = [(0.0, -0.022), (0.0, 0.056), (0.022, 0.086), (0.038, 0.058), (0.056, 0.094), (0.082, 0.080), (0.054, 0.000)]
## Swept back like a burning mane, with one tongue that is longer than all others. See foe_parts.flame.
FLAMES = [((0.004, 0.200, -0.005), 4, -30, 0.360, 0.086, -0.5), ((-0.030, 0.185, 0.025), -10, -44, 0.260, 0.070, -0.5), ((0.034, 0.165, 0.035), 12, -56, 0.290, 0.070, -0.5), ((0.004, 0.110, 0.070), -4, -78, 0.330, 0.074, 0.5)]
BACK = [((0.010, 0.400, 0.070), 6, -52, 0.300, 0.084, -0.6)] ## between the shoulder blades


def _ribs():
    """Dark ribs with fire between them, narrow at the waist and wide at the shoulders."""
    rows = [(-0.075, 0.090, 0.092), (0.050, 0.056, 0.068), (0.145, 0.088, 0.108), (0.195, 0.090, 0.110), (0.205, 0.072, 0.092),
            (0.240, 0.110, 0.130), (0.290, 0.114, 0.132), (0.300, 0.094, 0.110), (0.340, 0.196, 0.124, 0.014), (0.425, 0.220, 0.096, 0.020), (0.485, 0.046, 0.062, 0.010)]
    stuff = ["char", "char", "char", "fire", "fire", "char", "fire", "fire", "char", "char"]
    return Piece(foe.tube(rows, stuff, 6, start=30.0), "torso", SPINE, "cut")


def _head():
    skull = foe.tube([(-0.050, 0.050, 0.056, 0.000), (0.060, 0.082, 0.090, 0.004), (0.180, 0.096, 0.110, 0.008), (0.270, 0.050, 0.066, 0.010)], "char", 5, (False, True))
    face = foe.mask([(-0.055, 0.026, 0.142, 0.124), (0.040, 0.074, 0.150, 0.096), (0.130, 0.098, 0.140, 0.080), (0.230, 0.060, 0.112, 0.084)], [("fire", EYE), ("fire", MAW)], "char", "cut")
    return [Piece(skull, "head", NECK), face]


def _fire():
    head, back = (Form().merge(*(foe.flame(*flame, stuff=("fire", "accent", "accent"), columns=4) for flame in flames)) for flames in (FLAMES, BACK))
    return [Piece(head, "head", HEAD, "cut"), Piece(back, "torso", foe.TORSO, "cut")]


def _arms():
    """Charred through down to the elbows, where it glows."""
    rows = [(0.060, 0.036, 0.040), (0.000, 0.078, 0.076), (-0.245, 0.032, 0.036), (-0.285, 0.040, 0.046), (-0.360, 0.044, 0.048), (-0.500, 0.028, 0.032)]
    return pair(Piece(foe.tube([(h, w * 1.1, d * 1.1) for h, w, d in rows], ("char", "char", "fire", "char", "char"), 5, (True, False)), "arm_r", foe.SLEEVE, "cut"))


def _hands():
    """Fists with long fingers that end in points."""
    palm = foe.tube([(0.060, 0.026, 0.026), (0.020, 0.040, 0.046), (-0.030, 0.036, 0.046)], "char", 5, (False, True))
    fingers = [foe.spike((-0.004, -0.020, z), (-0.10, -1, z * 6), 0.105, 0.018, "accent", 3) for z in (-0.032, 0.000, 0.032)]
    return pair(Piece(palm.merge(*fingers), "grip_r", HAND, "cut"))


def _legs():
    thigh = [(0.020, 0.070, 0.080), (-0.400, 0.038, 0.044), (-0.450, 0.044, 0.050), (-0.540, 0.042, 0.050)]
    shin = [(-0.080, 0.043, 0.050), (-0.170, 0.044, 0.056, 0.008), (-0.385, 0.030, 0.034, 0.004)]
    foot = [(0.070, 0.026, -0.004), (-0.030, 0.034, 0.030), (-0.170, 0.050, -0.030)] # how far back, half-width, top
    points = [(x, y, z) for z, w, top in foot for x, y in ((-w, -0.045), (w, -0.045), (0.0, top))]
    sole = Form().add(points, [(s * 3 + i, s * 3 + (i + 1) % 3, s * 3 + 3 + (i + 1) % 3, s * 3 + 3 + i) for s in range(2) for i in range(3)] + [(2, 1, 0), (6, 7, 8)], "char").outward()
    return pair(Piece(foe.tube(thigh, ("char", "fire", "char"), 5, start=0), "leg_r", foe.LEG, "cut"),
                Piece(foe.tube(shin, "char", 5, start=0), "shin_r", foe.ANKLE_CLOTH, "cut"), Piece(sole, "foot_r", foe.SHOE, "cut"))


def pieces():
    return [_ribs(), *_head(), *_fire(), *_arms(), *_hands(), *_legs(), *cage.manacles(), *cage.stumps()]


CHARACTER = Character(
    body=BODY,
    palette=palette(skin=rgb("d9a884"), hair=rgb("332c3e"), cloth=rgb("54505f"), under=rgb("34303c"), metal=rgb("8a8794"), trim=rgb("c9a25a"), iron=rgb("5f5c69"), rust=rgb("6e5048"), char=rgb("6b4e55"), inner=rgb("1d1a24"), fire=FIRE, **TINTED),
    pieces=pieces, shell=cage.pieces, weapon=Weapon(near=0.0, reach=0.36, thick=0.09, edges=2),
)
