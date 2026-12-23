"""Verity: a knight with her hair up, in plate and a long cape, with a greatsword."""
import numpy as np

import armour
import cloth
import face
import hair
import hands
import legs
import measures
import sword
from form import RIBBON, Form, ball, curve, sweep
from paint import palette, rgb
from piece import Piece
from skin import HEAD, hanging

BULK = 1.05
PALETTE = palette(rgb("e8b594"), rgb("5c4c74"), rgb("4c5690"), rgb("3a3a5c"), rgb("e4e6f0"), rgb("d9ac55"))
SHEETS = cloth.sheets(BULK)
## The second slash of the combo starts where the first can be cut short.
FOLLOW_UPS = {"slash_left": ("slash_right", 29)}
KNOT = (0.0, 0.205, 0.120)


def pieces():
    outline = measures.trunk(BULK)
    return [
        *face.head(), *face.neck(), *_hair(), *hands.gauntlets(BULK),
        *armour.breastplate(outline), *armour.gorget(), *armour.pauldrons(), *armour.sleeves(BULK), *armour.elbows(BULK), *armour.bracers(BULK),
        *legs.trousers(BULK), *legs.leg_plates(BULK), *legs.sabatons(BULK),
        *cloth.shirt(outline), *cloth.belt(BULK), *cloth.skirt(BULK, SHEETS["skirt"]), *cloth.tassets(BULK, SHEETS["skirt"]), *cloth.tabard(BULK, SHEETS["skirt"]),
        *cloth.cape(BULK, SHEETS["cape"]), *sword.greatsword(),
    ]


def _hair():
    """Parted on the side and combed back into a braided knot."""
    hairline = [(0, 0.178), (25, 0.176), (45, 0.162), (58, 0.136), (66, 0.105), (74, 0.075), (84, 0.090), (97, 0.112), (112, 0.095), (126, 0.055), (145, 0.036), (180, 0.026)]
    form = hair.scalp(hairline, KNOT)
    fringe = [ # degrees, height and distance from the head, from the root to the tip
        ([(12, 0.229, 0.002), (30, 0.212, 0.017), (50, 0.172, 0.021), (63, 0.116, 0.011)], 0.0235, 1.00),
        ([(12, 0.231, 0.004), (24, 0.210, 0.022), (37, 0.168, 0.024), (45, 0.121, 0.013)], 0.0220, 1.06),
        ([(11, 0.230, 0.006), (15, 0.206, 0.024), (22, 0.166, 0.023), (29, 0.128, 0.013)], 0.0165, 0.94),
        ([(8, 0.231, 0.006), (4, 0.208, 0.025), (0, 0.166, 0.023), (4, 0.116, 0.011)], 0.0165, 1.04),
        ([(8, 0.231, 0.005), (-8, 0.209, 0.025), (-19, 0.168, 0.025), (-19, 0.118, 0.012)], 0.0215, 0.96),
        ([(6, 0.230, 0.004), (-20, 0.211, 0.023), (-36, 0.170, 0.026), (-40, 0.112, 0.013)], 0.0235, 1.05),
        ([(4, 0.228, 0.002), (-32, 0.212, 0.018), (-54, 0.172, 0.023), (-62, 0.108, 0.012)], 0.0235, 0.98),
        ([(10, 0.232, 0.009), (-1, 0.212, 0.031), (-10, 0.172, 0.031), (-6, 0.128, 0.017)], 0.0100, 1.12),
        ([(12, 0.232, 0.009), (28, 0.213, 0.029), (31, 0.172, 0.031), (37, 0.134, 0.018)], 0.0095, 1.12),
    ]
    for places, width, shade in fringe:
        form.merge(hair.lock(places, width, shade=shade, steps=9))
    for side in (-1, 1): # in front of the ears, curling in at the end
        form.merge(hair.lock([(60 * side, 0.200, 0.006), (72 * side, 0.140, 0.019), (71 * side, 0.060, 0.014), (62 * side, -0.010, 0.016), (60 * side, -0.062, 0.004)], 0.0150, shade=1.02, steps=11, full=0.5))
        form.merge(hair.lock([(72 * side, 0.188, 0.004), (82 * side, 0.130, 0.014), (80 * side, 0.070, 0.012), (74 * side, 0.022, 0.012)], 0.0120, shade=0.92, steps=8, full=0.45))
        form.merge(hair.lock([(150 * side, 0.040, 0.002), (156 * side, 0.010, 0.010), (150 * side, -0.026, 0.004)], 0.0090, shade=0.95, steps=6)) # loose at the neck
    form.merge(hair.lock([(170, 0.228, 0.000), (176, 0.262, 0.022), (190, 0.268, 0.052)], 0.0075, shade=1.05, steps=6))
    bun = hair.braided_knot(KNOT, (0, 0.45, 0.89))

    knot = np.array(KNOT)
    dress = Form()
    dress.merge(sweep([knot + (-0.084, -0.026, 0.018), knot + (0.0, 0.012, 0.022), knot + (0.090, 0.050, 0.024)], [0.0045, 0.0045, 0.0045], "trim", (0, 0, 1), section=[(np.cos(a), np.sin(a)) for a in np.linspace(0, 2 * np.pi, 6, endpoint=False)]))
    top = knot + (0.090, 0.050, 0.024) # a pin with a small crown
    dress.merge(ball(0.0125, "glow", top + (0.006, 0.003, 0), columns=8, rows=6, shade=0.95), ball(0.0085, "trim", knot + (-0.088, -0.028, 0.018), columns=6, rows=4))
    for lean in (-0.7, 0.0, 0.7):
        way = np.array([np.cos(0.5 + lean), np.sin(0.5 + lean), 0])
        dress.merge(sweep([top + way * 0.012, top + way * 0.022, top + way * 0.036], [0.004, 0.0052, 0.0008], "trim", (0, 0, 1), 0.7, [(1, 0), (0, 1), (-1, 0), (0, -1)]))
    bow = knot + (0, -0.050, 0.018)
    for side in (-1, 1):
        loop = curve([bow, bow + (0.026 * side, 0.020, 0.018), bow + (0.060 * side, 0.016, 0.016), bow + (0.056 * side, -0.010, 0.018), bow + (0.022 * side, -0.006, 0.020), bow], 11)
        dress.merge(sweep(loop, [0.006, 0.010, 0.013, 0.0145, 0.015, 0.015, 0.0145, 0.013, 0.011, 0.009, 0.006], "tint", (0, -0.35, 1), 0.16, RIBBON, 0.96))
    dress.merge(ball(0.0115, "tint", bow + (0, 0, 0.012), (1.1, 1.0, 0.8), 8, 4, 0.9))
    tails = Form()
    for side in (-1, 1):
        path = [(0.008 * side, 0.158, 0.142), (0.030 * side, 0.090, 0.170), (0.046 * side, 0.000, 0.176), (0.040 * side, -0.100, 0.166), (0.050 * side, -0.185 - 0.035 * (side > 0), 0.158)]
        tails.merge(hair.ribbon(path, 0.0155, "tint", (0.25 * side, 0, 1), 0.92, 12, 0.10))
    return [Piece(face.placed(form), "head", HEAD, rounded=lambda points: hair.as_one(face.unplaced(points))), Piece(face.placed(bun), "head", HEAD), Piece(face.placed(dress), "head", HEAD), Piece(face.placed(tails), "head", hanging(SHEETS["hair"]))]
