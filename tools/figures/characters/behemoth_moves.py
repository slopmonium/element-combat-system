"""How the Behemoth moves. Everything about it is heavy: it leans into what it does long before it does it,
and takes as long to stop. See kit/moves/prowling.py for what the parts mean. Lengths are real ones: it
stands two and a half metres tall."""
from kit.moves.pace import GALLOP, TROT, WALK, Pace, joined, rounds
from kit.moves.poses import HIT, REST, Keyed
from kit.moves.prowling import both, carried, swaying

from characters.behemoth import BODY


def lying(paw, body, lean, further=(0, 0, 0)):
    """A paw that goes wherever the trunk does, and its sole."""
    return carried(BODY, paw, body, lean, further)


def shifting(last, middle, aside, up, breaths, late=0.0, step=4):
    """The trunk goes from side to side once in a round, and up and down more often."""
    ways, rises = swaying(last, middle, (aside, 0, 0), 1, late, step), swaying(last, middle, (0, up, 0), breaths, late, step)
    return [(frame, (way[0], rise[1], middle[2])) for (frame, way), (_frame, rise) in zip(ways, rises)]


# Standing like a rock. Its flanks heave, and the head swings slowly from side to side.
ROUND = 240
READY = Keyed(ROUND, loop=True, keys={
    "body": shifting(ROUND, (0, -0.10, 0.02), 0.030, 0.022, 3),
    "lean": [(0, (-1, 0, 0))],
    "chest": swaying(ROUND, (-1, 0, 0), (1.5, 1.2, 0), 3, 0.05),
    "hips": swaying(ROUND, (1, 0, 0), (0, 1.5, 1.2), 1, 0.05),
    "head": [(0, (2, 0, 0)), (56, (3, 10, 3)), (104, (1, 8, 2)), (150, (3, -11, -3)), (204, (2, -7, -2))],
    "jaw": swaying(ROUND, (-3, 0, 0), (3, 0, 0), 3, 0.1),
    "hand_l": [(0, (-0.04, 0, -0.16))], "hand_r": [(0, (0.04, 0, 0.10))], "foot_l": [(0, (-0.05, 0, 0.14))], "foot_r": [(0, (0.05, 0, -0.14))],
    "ear_r": [(0, REST), (120, REST), (126, (-6, 0, -14)), (132, (4, 0, 0)), (138, (-2, 0, -8)), (148, REST)],
    "ear_l": [(0, REST), (40, REST), (46, (-6, 0, 12)), (54, REST)],
    "tail_root": swaying(ROUND, (0, 0, 0), (0, 9, 0), 2, 0.0), "tail_tip": swaying(ROUND, (0, 0, 0), (0, 14, 0), 2, 0.12),
})


# It walks like a bear: the head hangs, and the shoulders roll over each foreleg.
STEPS = 72
WALKING = Pace(stride=2.1, last=STEPS, lands=WALK, stance=0.62, lift=(0.26, 0.20), push=30, kick=12, toes=4).keyed({
    "body": shifting(STEPS, (0, -0.16, 0), 0.075, 0.030, 2, 0.05, 3),
    "lean": swaying(STEPS, (-1, 0, 0), (0.8, 0, 2.6), 1, 0.05, 3),
    "hips": swaying(STEPS, (1, 0, 0), (0, 5, 3.0), 1, 0.30, 3),
    "chest": swaying(STEPS, (-2, 0, 0), (0, -5, -4.0), 1, 0.33, 3),
    "head": swaying(STEPS, (-3, 0, 0), (2.5, 0, 0), 2, 0.2, 3),
    "jaw": swaying(STEPS, (-4, 0, 0), (2, 0, 0), 2, 0.3, 3),
    "tail_root": swaying(STEPS, (0, 0, 0), (0, 10, 0), 1, 0.40, 3), "tail_tip": swaying(STEPS, (0, 0, 0), (0, 14, 0), 1, 0.52, 3),
})


# In a hurry it trots, and the whole mass goes up and down.
TROTS = 48
RUNNING = Pace(stride=3.3, last=TROTS, lands=TROT, stance=0.40, lift=(0.34, 0.26), push=36, kick=14, toes=5).keyed({
    "body": shifting(TROTS, (0, -0.17, 0), 0.040, 0.070, 2, 0.10, 2),
    "lean": swaying(TROTS, (-2, 0, 0), (2.0, 0, 2.0), 1, 0.05, 2),
    "hips": swaying(TROTS, (1, 0, 0), (0, 5, 2.5), 1, 0.25, 2),
    "chest": swaying(TROTS, (-2, 0, 0), (0, -5, -3.0), 1, 0.25, 2),
    "head": swaying(TROTS, (0, 0, 0), (4, 0, 0), 2, 0.3, 2),
    "jaw": swaying(TROTS, (-9, 0, 0), (4, 0, 0), 2, 0.4, 2),
    "tail_root": swaying(TROTS, (-14, 0, 0), (4, 6, 0), 2, 0.40, 2), "tail_tip": swaying(TROTS, (-8, 0, 0), (6, 8, 0), 2, 0.52, 2),
})


# One paw goes up and back, and comes round with the weight of the whole chest behind it.
SWIPED = 48
SWIPE = Keyed(105, blows=[SWIPED], main=[0, 16, 34, 41, SWIPED, 56, 72, 105], keys={
    "body": [(0, REST), (18, (-0.16, -0.16, 0.18)), (34, (-0.20, -0.22, 0.24)), (41, (-0.12, -0.08, 0.05)), (SWIPED, (-0.02, -0.14, -0.30), HIT), (58, (0.06, -0.22, -0.34)), (78, (0.04, -0.18, -0.16)), (105, REST)],
    "lean": [(0, REST), (18, (2, -4, 5)), (34, (6, -8, 7)), (SWIPED, (-1, 7, -3), HIT), (58, (-6, 10, -6)), (78, (-3, 4, -2)), (105, REST)],
    "hips": [(0, REST), (32, (4, 8, 0)), (50, (-3, -8, 0)), (105, REST)],
    "chest": [(0, REST), (18, (3, -9, 0)), (34, (7, -20, -6)), (SWIPED, (2, 15, 4), HIT), (57, (-4, 24, 6)), (76, (-3, 10, 2)), (105, REST)],
    "head": [(0, REST), (18, (4, 4, 0)), (34, (14, 6, -8)), (SWIPED, (18, 4, 8), HIT), (58, (6, 10, 8)), (78, (2, 4, 2)), (105, REST)],
    "jaw": [(0, REST), (30, (-16, 0, 0)), (44, (-32, 0, 0)), (56, (-26, 0, 0)), (78, (-6, 0, 0)), (105, REST)],
    "hand_r": [(0, REST), (12, REST), (24, (0.25, 0.75, 0.10)), (34, (0.50, 1.20, 0.05)), (41, (0.45, 1.10, -0.75)), (SWIPED, (-0.35, 0.72, -1.55), HIT), (54, (-1.05, 0.30, -1.15)), (62, (-0.80, 0.0, -0.80), HIT), (80, (-0.80, 0.0, -0.80)), (90, (-0.35, 0.20, -0.35)), (100, REST), (105, REST)],
    "sole_hand_r": [(0, REST), (12, (-14, 0, 0)), (24, (-42, 0, 0)), (34, (12, -20, -20)), (41, (30, -10, 20)), (SWIPED, (18, 35, 35), HIT), (55, (-8, 45, 20)), (62, (0, 30, 0)), (80, (0, 30, 0)), (90, (-26, 12, 0)), (100, REST)],
    "sole_foot_r": [(0, REST), (36, REST), (50, (-24, 0, 0)), (70, (-20, 0, 0)), (90, REST)], "sole_foot_l": [(0, REST), (38, REST), (52, (-14, 0, 0)), (70, (-10, 0, 0)), (90, REST)],
    "tail_root": [(0, REST), (34, (-16, 14, 0)), (56, (0, -18, 0)), (105, REST)], "tail_tip": [(0, REST), (40, (-10, 18, 0)), (62, (0, -22, 0)), (105, REST)],
})


# The chin goes down to the ground and comes up under whoever stands there.
TOSSED = 57
TOSS = Keyed(117, blows=[TOSSED], main=[0, 18, 36, 46, TOSSED, 66, 84, 117], keys={
    "body": [(0, REST), (22, (0, -0.26, 0.16)), (42, (0, -0.29, 0.22)), (50, (0, -0.30, -0.10)), (TOSSED, (0, -0.16, -0.42), HIT), (64, (0, -0.13, -0.40)), (84, (0, -0.18, -0.18)), (117, REST)],
    "lean": [(0, REST), (22, (-4, 0, 0)), (42, (-5, 0, 0)), (50, (-4, 0, 0)), (TOSSED, (4, 0, 0), HIT), (65, (9, 0, 0)), (84, (2, 0, 0)), (117, REST)],
    "hips": [(0, REST), (42, (6, 0, 0)), (60, (-6, 0, 0)), (117, REST)],
    "chest": [(0, REST), (22, (-5, 0, 0)), (42, (-8, 5, 0)), (TOSSED, (7, -4, 0), HIT), (66, (11, -4, 0)), (86, (2, 0, 0)), (117, REST)],
    "head": [(0, REST), (22, (-9, 4, 0)), (42, (-11, 8, 5)), (50, (-9, 4, 4)), (TOSSED, (20, -4, -8), HIT), (64, (42, -8, -12)), (84, (14, 0, 0)), (117, REST)],
    "jaw": [(0, REST), (30, (0, 0, 0)), (52, (1, 0, 0)), (64, (-4, 0, 0)), (80, (-22, 0, 0)), (98, (-8, 0, 0)), (117, REST)],
    "hand_l": [(0, REST), (42, REST), (48, (-0.04, 0.16, -0.36)), (54, (-0.06, 0, -0.62), HIT), (88, (-0.06, 0, -0.62)), (98, (-0.05, 0.16, -0.30)), (108, REST), (117, REST)],
    "sole_hand_l": [(0, REST), (42, REST), (48, (-22, 0, 0)), (54, REST), (88, REST), (97, (-26, 0, 0)), (108, REST)],
    "sole_foot_l": [(0, REST), (46, REST), (58, (-26, 0, 0)), (76, (-16, 0, 0)), (92, REST)], "sole_foot_r": [(0, REST), (46, REST), (58, (-30, 0, 0)), (76, (-18, 0, 0)), (92, REST)],
    **both("ear", [(0, REST), (40, (16, 0, 0)), (62, (-10, 0, 0)), (90, REST)]),
    "tail_root": [(0, REST), (42, (-22, 0, 0)), (62, (10, 0, 0)), (92, REST)], "tail_tip": [(0, REST), (46, (-16, 0, 0)), (68, (16, 0, 0)), (98, REST)],
})


# It draws a breath that fills its whole chest, plants its feet, and sweeps from its left to its right.
OPENS, ENDS = 75, 171
WIDE = 45 ## degrees to either side
BREATH = Keyed(204, blows=[OPENS], main=[0, 24, 52, 66, OPENS, 99, 123, 147, ENDS, 184, 204], keys={
    "body": [(0, REST), (30, (0, -0.14, 0.22)), (56, (0, -0.20, 0.28)), (68, (0, -0.24, 0.05)), (OPENS, (0, -0.24, -0.16), HIT), (123, (0, -0.24, -0.10)), (ENDS, (0, -0.24, -0.06)), (186, (0, -0.20, 0.02)), (204, REST)],
    "lean": [(0, REST), (30, (5, 0, 0)), (56, (7, 0, 0)), (OPENS, (-3, 4, 0), HIT), (123, (-3, 0, 0)), (ENDS, (-3, -4, 0)), (204, REST)],
    "hips": [(0, REST), (56, (-6, 0, 0)), (OPENS, (4, 0, 0)), (ENDS, (4, 0, 0)), (204, REST)],
    "chest": [(0, REST), (30, (7, 2, 0)), (56, (10, 8, 0)), (OPENS, (-2, 16, 0), HIT), (123, (-3, 0, 0)), (ENDS, (-2, -16, 0)), (186, (-4, -6, 0)), (204, REST)],
    "head": [(0, REST), (30, (16, 4, 0)), (56, (34, 16, 0)), (66, (10, 34, 0)), (OPENS, (2, WIDE, 0), HIT), (87, (1, WIDE * 0.75, 1)), (99, (2, WIDE * 0.5, -1)), (111, (1, WIDE * 0.25, 1)), (123, (2, 0, -1)), (135, (1, -WIDE * 0.25, 1)), (147, (2, -WIDE * 0.5, -1)), (159, (1, -WIDE * 0.75, 1)), (ENDS, (2, -WIDE, 0)), (186, (-10, -16, 0)), (204, REST)],
    "jaw": [(0, REST), (24, (-10, 0, 0)), (52, (0, 0, 0)), (64, (-4, 0, 0)), (OPENS, (-36, 0, 0), HIT), (99, (-33, 0, 0)), (123, (-37, 0, 0)), (147, (-33, 0, 0)), (166, (-36, 0, 0)), (178, (-8, 0, 0)), (190, (-14, 0, 0)), (204, REST)],
    **both("hand", [(0, REST), (54, REST), (62, (0.10, 0.20, -0.20)), (70, (0.16, 0, -0.34), HIT), (180, (0.16, 0, -0.34)), (190, (0.08, 0.16, -0.14)), (200, REST), (204, REST)]),
    **both("sole_hand", [(0, REST), (54, REST), (62, (-20, 0, 0)), (70, REST), (180, REST), (189, (-24, 0, 0)), (200, REST)]),
    **both("ear", [(0, REST), (50, (-8, 0, 0)), (OPENS, (18, 0, 0)), (ENDS, (18, 0, 0)), (204, REST)]),
    "tail_root": [(0, REST), (54, (-26, 0, 0)), (OPENS, (-6, 0, 0)), (123, (-10, 10, 0)), (ENDS, (-6, -8, 0)), (204, REST)], "tail_tip": [(0, REST), (58, (-20, 0, 0)), (82, (4, 0, 0)), (132, (-6, 14, 0)), (178, (0, -12, 0)), (204, REST)],
})


# It scrapes the ground twice, drops its head and runs. Afterwards its front paws have to stop all of it.
STARTS, STRIDES = 78, 26
STOPS = STARTS + 3 * STRIDES
STORMING = Pace(stride=14.0 / 3, last=STRIDES, lands=GALLOP, stance=0.21, lift=(0.50, 0.34), highest=0.40, push=34, kick=8, toes=6, ahead=(0.62, 0.72)).keyed({
    "body": [(0, (0, -0.18, 0)), (4, (0, -0.24, 0)), (9, (0, -0.14, -0.08)), (13, (0, -0.20, -0.04)), (17, (0, -0.24, 0)), (22, (0, -0.02, 0.03))],
    "lean": [(0, (-5, 0, 0)), (5, (3, 0, 0)), (9, (5, 0, 0)), (14, (-3, 0, 0)), (18, (-8, 0, 0)), (22, (-8, 0, 0))],
    "hips": [(0, (12, 0, 0)), (5, (-2, 0, 0)), (9, (-11, 0, 0)), (14, (-5, 0, 0)), (19, (11, 0, 0)), (23, (17, 0, 0))],
    "chest": [(0, (-7, 0, 0)), (5, (1, 0, 0)), (9, (6, 0, 0)), (14, (2, 0, 0)), (19, (-8, 0, 0)), (23, (-10, 0, 0))],
    "head": [(0, (-6, 0, 0)), (9, (-10, 0, 0)), (20, (0, 0, 0))],
    "jaw": [(0, (-6, 0, 0)), (9, (-14, 0, 0)), (18, (-5, 0, 0))],
    **both("ear", [(0, (16, 0, 0)), (9, (22, 0, 0)), (18, (14, 0, 0))]),
    "tail_root": [(0, (-34, 0, 0)), (9, (-20, 0, 0)), (20, (-44, 0, 0))], "tail_tip": [(4, (-10, 0, 0)), (13, (10, 0, 0)), (22, (-14, 0, 0))],
})
SCRAPING = {
    "body": [(0, REST), (14, (-0.14, -0.18, 0.16)), (30, (-0.15, -0.20, 0.20)), (50, (-0.12, -0.24, 0.24)), (66, (0, -0.36, 0.34))],
    "lean": [(0, REST), (16, (-3, 0, 3)), (50, (-4, 0, 3)), (68, (-5, 0, 0))],
    "hips": [(0, REST), (50, (4, 0, 0)), (68, (12, 0, 0))], "chest": [(0, REST), (16, (-3, 0, 0)), (68, (-7, 0, 0))],
    "head": [(0, REST), (14, (-8, 0, 0)), (24, (-12, 6, 6)), (34, (-7, -2, 0)), (44, (-11, 6, 6)), (54, (-5, 0, 0)), (68, (-3, 0, 0))],
    "jaw": [(0, REST), (16, (-5, 0, 0)), (28, (-12, 0, 0)), (38, (-4, 0, 0)), (50, (-10, 0, 0)), (68, (-4, 0, 0))],
    "hand_r": [(0, REST), (10, REST), (16, (0.02, 0.34, -0.42)), (21, (0.02, 0, -0.52), HIT), (29, (0.02, 0, 0.20)), (36, (0.02, 0.36, -0.36)), (41, (0.02, 0, -0.52), HIT), (49, (0.02, 0, 0.22)), (57, (0.02, 0.22, -0.10)), (64, REST), (71, REST)],
    "sole_hand_r": [(0, REST), (10, REST), (16, (-18, 0, 0)), (21, (4, 0, 0)), (29, (-34, 0, 0)), (36, (-20, 0, 0)), (41, (4, 0, 0)), (49, (-36, 0, 0)), (57, (-26, 0, 0)), (64, REST), (71, (-16, 0, 0))],
    "hand_l": [(0, REST), (70, REST)], "sole_hand_l": [(0, REST), (66, REST), (71, (-20, 0, 0))],
    "foot_l": [(0, REST), (52, REST), (58, (0, 0.12, 0.10)), (64, (0, 0, 0.22)), (72, (0, 0, 0.22))], "sole_foot_l": [(0, REST), (52, REST), (58, (-16, 0, 0)), (64, REST), (72, (-12, 0, 0))],
    "foot_r": [(0, REST), (72, REST)], "sole_foot_r": [(0, REST), (64, REST), (72, (-20, 0, 0))],
    **both("ear", [(0, REST), (20, (12, 0, 0)), (68, (18, 0, 0))]),
    "tail_root": [(0, REST), (20, (-18, 10, 0)), (32, (-18, -10, 0)), (46, (-20, 10, 0)), (68, (-34, 0, 0))], "tail_tip": [(0, REST), (24, (-10, 16, 0)), (36, (-10, -16, 0)), (50, (-10, 14, 0)), (70, (-14, 0, 0))],
}
BRAKING = {
    "body": [(STOPS + 6, (0, -0.24, -0.36), HIT), (STOPS + 14, (0, -0.26, -0.40)), (STOPS + 28, (0, -0.24, -0.12)), (222, REST)],
    "lean": [(STOPS + 6, (-5, 0, 0), HIT), (STOPS + 14, (-6, 0, 0)), (STOPS + 30, (1, 0, 0)), (222, REST)],
    "hips": [(STOPS + 6, (14, 0, 0)), (STOPS + 16, (12, 0, 0)), (STOPS + 32, (2, 0, 0)), (222, REST)],
    "chest": [(STOPS + 6, (-3, 0, 0)), (STOPS + 16, (-6, 0, 0)), (STOPS + 32, (3, 0, 0)), (222, REST)],
    "head": [(STOPS + 6, (4, 0, 0)), (STOPS + 16, (0, 0, 0)), (STOPS + 28, (6, 8, 6)), (STOPS + 40, (4, -9, -7)), (STOPS + 52, (3, 4, 2)), (222, REST)],
    "jaw": [(STOPS + 8, (-20, 0, 0)), (STOPS + 30, (-10, 0, 0)), (222, REST)],
    **both("hand", [(STOPS + 5, (0.10, 0, -0.72), HIT), (STOPS + 34, (0.10, 0, -0.72)), (STOPS + 45, (0.05, 0.18, -0.34)), (STOPS + 56, REST), (222, REST)]),
    **both("sole_hand", [(STOPS + 5, (0, 0, 0)), (STOPS + 34, REST), (STOPS + 44, (-26, 0, 0)), (STOPS + 56, REST)]),
    **both("foot", [(STOPS + 9, (0.06, 0, -0.34), HIT), (STOPS + 40, (0.06, 0, -0.34)), (STOPS + 50, (0.03, 0.14, -0.14)), (STOPS + 60, REST), (222, REST)]),
    **both("sole_foot", [(STOPS + 9, REST), (STOPS + 40, REST), (STOPS + 49, (-22, 0, 0)), (STOPS + 60, REST)]),
    **both("ear", [(STOPS + 8, (-6, 0, 0)), (222, REST)]),
    "tail_root": [(STOPS + 8, (-50, 0, 0)), (STOPS + 30, (4, 0, 0)), (222, REST)], "tail_tip": [(STOPS + 12, (-24, 0, 0)), (STOPS + 36, (10, 0, 0)), (222, REST)],
}
CHARGE = Keyed(222, blows=[STARTS], main=[0, 21, 29, 41, 49, 66, *range(STARTS, STOPS, 5), STOPS, STOPS + 6, STOPS + 16, STOPS + 34, 222], keys=joined(SCRAPING, rounds(STORMING, STARTS, 3), BRAKING))


# It rises on its hind legs, roars for its side, and comes down on the ground.
CALLED = 144
TALL = ((0, 0.42, 0.42), (44, 0, 0))
ROAR = Keyed(186, blows=[CALLED], main=[0, 18, 34, 52, 70, 100, 128, 137, CALLED, 154, 186], keys={
    "body": [(0, REST), (20, (0, -0.24, 0.16)), (34, (0, 0.00, 0.30)), (54, TALL[0]), (76, (0.04, 0.44, 0.42)), (100, (-0.04, 0.44, 0.42)), (126, TALL[0]), (136, (0, 0.22, 0.16)), (CALLED, (0, -0.30, -0.14), HIT), (156, (0, -0.34, -0.14)), (186, REST)],
    "lean": [(0, REST), (20, (-7, 0, 0)), (34, (18, 0, 0)), (54, TALL[1]), (76, (45, 0, 2)), (100, (45, 0, -2)), (126, TALL[1]), (136, (22, 0, 0)), (CALLED, (-8, 0, 0), HIT), (158, (-5, 0, 0)), (186, REST)],
    "hips": [(0, REST), (20, (8, 0, 0)), (54, (-8, 0, 0)), (126, (-8, 0, 0)), (CALLED, (10, 0, 0)), (186, REST)],
    "chest": [(0, REST), (20, (-6, 0, 0)), (54, (-6, 0, 0)), (64, (4, 0, 0)), (84, (6, 7, 0)), (106, (6, -7, 0)), (126, (8, 0, 0)), (CALLED, (-6, 0, 0), HIT), (186, REST)],
    "head": [(0, REST), (20, (-10, 0, 0)), (50, (-8, 0, 0)), (62, (26, 0, 0)), (78, (22, 14, 5)), (94, (26, -4, 0)), (108, (22, -15, -5)), (126, (28, 0, 0)), (CALLED, (4, 0, 0), HIT), (156, (0, 0, 0)), (186, REST)],
    "jaw": [(0, REST), (22, (0, 0, 0)), (50, (-6, 0, 0)), (62, (-40, 0, 0)), (74, (-34, 0, 0)), (86, (-41, 0, 0)), (98, (-34, 0, 0)), (110, (-41, 0, 0)), (128, (-36, 0, 0)), (CALLED, (-6, 0, 0)), (160, (-16, 0, 0)), (186, REST)],
    "hand_r": [(0, REST), (22, REST), (34, (0.05, 0.60, 0.10)), (54, lying("hand_r", *TALL, (0.20, 0.30, -0.35))[0]), (90, lying("hand_r", *TALL, (0.26, 0.38, -0.30))[0]), (126, lying("hand_r", *TALL, (0.16, 0.42, -0.40))[0]), (136, (0.10, 0.95, -0.40)), (CALLED, (0.10, 0, -0.40), HIT), (168, (0.10, 0, -0.40)), (176, (0.06, 0.12, -0.18)), (184, REST), (186, REST)],
    "hand_l": [(0, REST), (20, REST), (32, (-0.05, 0.60, 0.10)), (52, lying("hand_l", *TALL, (-0.20, 0.30, -0.25))[0]), (90, lying("hand_l", *TALL, (-0.26, 0.38, -0.20))[0]), (126, lying("hand_l", *TALL, (-0.16, 0.42, -0.30))[0]), (136, (-0.10, 0.95, -0.50)), (CALLED, (-0.10, 0, -0.52), HIT), (160, (-0.10, 0, -0.52)), (168, (-0.06, 0.14, -0.34)), (177, REST), (186, REST)],
    **both("sole_hand", [(0, REST), (22, REST), (32, (-30, 0, 0)), (54, (-6, 0, 0)), (90, (4, 0, 0)), (126, (14, 0, 0)), (137, (14, 0, 0)), (CALLED, REST, HIT), (160, REST), (169, (-22, 0, 0)), (180, REST)]),
    **both("ear", [(0, REST), (56, (14, 0, 0)), (126, (16, 0, 0)), (160, REST)]),
    "tail_root": [(0, REST), (30, (-20, 0, 0)), (48, (36, 0, 0)), (56, (32, 0, 0)), (90, (32, 14, 0)), (120, (32, -14, 0)), (150, (-20, 0, 0)), (186, REST)], "tail_tip": [(0, REST), (60, (10, 0, 0)), (96, (10, 18, 0)), (126, (10, -18, 0)), (156, (-14, 0, 0)), (186, REST)],
})


# Staggered: it still stands, but the weight drags it from one side to the other.
DAZE = 132
DAZED = Keyed(DAZE, loop=True, main=list(range(0, DAZE + 1, 12)), keys={
    "body": swaying(DAZE, (0, -0.20, 0.05), (0.16, 0, 0.04), 1),
    "lean": swaying(DAZE, (-5, 0, 0), (1.5, 0, -5), 1, 0.04),
    "hips": swaying(DAZE, (5, 0, 0), (0, 5, -4), 1, 0.10), "chest": swaying(DAZE, (-5, 0, 0), (0, -5, -4), 1, 0.14),
    "head": swaying(DAZE, (-9, 0, 0), (4, 16, -11), 1, 0.24), "jaw": swaying(DAZE, (-14, 0, 0), (4, 5, 0), 1, 0.30),
    **both("ear", swaying(DAZE, (10, 0, 14), (6, 0, 0), 1, 0.35)),
    **both("hand", [(0, (0.18, 0, -0.16))]), **both("foot", [(0, (0.15, 0, 0.06))]),
    "tail_root": swaying(DAZE, (6, 0, 0), (0, 10, 0), 1, 0.25), "tail_tip": swaying(DAZE, (6, 0, 0), (0, 14, 0), 1, 0.35),
})


# It rears once more, its forelegs give way, and it rolls onto its left side.
LIES, SIDE = (-0.10, -0.42, 0.06), (0, 5, 80)
DEFEAT = Keyed(96, main=[0, 14, 28, 44, 56, 64, 72, 96], keys={
    "body": [(0, REST), (14, (0.05, -0.20, 0.12)), (30, (0.03, -0.30, -0.04)), (46, (-0.05, -0.42, 0.02)), (58, LIES, HIT), (64, (-0.10, -0.37, 0.06)), (72, LIES), (96, LIES)],
    "lean": [(0, REST), (14, (11, 0, -4)), (30, (-6, 3, 10)), (46, (-5, 5, 44)), (58, SIDE, HIT), (64, (0, 5, 76)), (72, SIDE), (96, SIDE)],
    "hips": [(0, REST), (30, (-4, 0, 0)), (58, (2, -5, 0)), (96, (3, -6, 0))], "chest": [(0, REST), (14, (8, 0, 0)), (32, (-7, 0, 0)), (58, (0, 5, 0)), (96, (0, 6, 0))],
    "head": [(0, REST), (14, (26, 8, 0)), (30, (14, 0, -8)), (48, (8, 0, -20)), (62, (0, 4, 6), HIT), (70, (2, 4, 1)), (80, (0, 4, 5)), (96, (0, 4, 5))],
    "jaw": [(0, REST), (14, (-36, 0, 0)), (30, (-8, 0, 0)), (62, (-6, 0, 0)), (74, (-16, 0, 0)), (96, (-15, 0, 0))],
    **both("ear", [(0, REST), (16, (14, 0, 0)), (62, (0, 0, 0)), (96, (6, 0, 0))]),
    "tail_root": [(0, REST), (18, (-24, 0, 0)), (48, (6, 0, 0)), (96, (2, 0, 0))], "tail_tip": [(0, REST), (24, (-18, 0, 0)), (60, (-10, 0, 0)), (96, (0, 0, 0))],
    **{paw: [(0, REST), (22 + late, REST), (42 + late, lying(paw, (-0.05, -0.40, 0.02), (0, 4, 38), further)[0]), (60, lying(paw, LIES, SIDE, further)[0]), (96, lying(paw, LIES, SIDE, rest)[0])]
       for paw, late, further, rest in (("hand_l", 0, (1.00, 0.34, -0.12), (0.98, 0.30, -0.06)), ("hand_r", 3, (0, 0.24, -0.34), (0, 0.20, -0.22)), ("foot_l", 5, (0.55, 0.34, 0.06), (0.50, 0.30, 0.14)), ("foot_r", 2, (0, 0.20, 0.16), (0, 0.18, 0.26)))},
    **{f"sole_{paw}": [(0, REST), (24, REST), (44, (-20, 5, 38)), (60, (-28, 5, 80)), (96, (-30, 5, 80))] for paw in ("hand_l", "hand_r", "foot_l", "foot_r")},
})


# In the air the legs look for the ground.
DROP = 48
FALL = Keyed(DROP, loop=True, main=list(range(0, DROP + 1, 6)), keys={
    "body": [(0, (0, 0.22, 0))], "lean": swaying(DROP, (-5, 0, 0), (1.5, 0, 2), 1), "hips": [(0, (-6, 0, 0))], "chest": [(0, (4, 0, 0))],
    "head": swaying(DROP, (6, 0, 0), (2, 0, 0), 1, 0.2), "jaw": [(0, (-20, 0, 0))], **both("ear", swaying(DROP, (-8, 0, -6), (5, 0, 0), 2)),
    **{paw: swaying(DROP, place, (0, 0.07, 0.11), 1, late) for paw, place, late in (("hand_l", (-0.06, 0.12, -0.24), 0.0), ("hand_r", (0.06, 0.12, -0.24), 0.5), ("foot_l", (-0.06, 0.08, 0.26), 0.3), ("foot_r", (0.06, 0.08, 0.26), 0.8))},
    **{f"sole_{paw}": [(0, (-24, 0, 0))] for paw in ("hand_l", "hand_r", "foot_l", "foot_r")},
    "tail_root": swaying(DROP, (-30, 0, 0), (0, 6, 0), 1), "tail_tip": swaying(DROP, (-14, 0, 0), (0, 10, 0), 1, 0.2),
})


# Over an edge: front paws on it, a push, and the hind legs are drawn up after it.
CLIMB = Keyed(42, main=[0, 7, 14, 21, 28, 42], keys={
    "body": [(0, REST), (7, (0, 0.06, 0.06)), (16, (0, 0.26, -0.06)), (26, (0, 0.10, -0.12)), (42, REST)],
    "lean": [(0, REST), (7, (20, 0, 0)), (16, (16, 0, 0)), (26, (-8, 0, 0)), (42, REST)],
    "hips": [(0, REST), (9, (-8, 0, 0)), (21, (12, 0, 0)), (42, REST)], "chest": [(0, REST), (7, (6, 0, 0)), (21, (-8, 0, 0)), (42, REST)], "head": [(0, REST), (7, (-6, 0, 0)), (24, (8, 0, 0)), (42, REST)],
    "hand_l": [(0, REST), (7, (-0.03, 0.80, -0.36)), (14, (-0.03, 0.62, -0.30)), (26, REST), (42, REST)], "hand_r": [(0, REST), (8, (0.03, 0.74, -0.32)), (16, (0.03, 0.50, -0.22)), (28, REST), (42, REST)],
    "foot_l": [(0, REST), (9, REST), (19, (-0.05, 0.42, -0.16)), (30, REST), (42, REST)], "foot_r": [(0, REST), (12, REST), (21, (0.05, 0.42, -0.12)), (33, REST), (42, REST)],
    "sole_foot_l": [(0, REST), (9, (-38, 0, 0)), (19, (-26, 0, 0)), (30, REST)], "sole_foot_r": [(0, REST), (12, (-38, 0, 0)), (21, (-26, 0, 0)), (33, REST)],
    "tail_root": [(0, REST), (10, (-26, 0, 0)), (24, (-28, 0, 0)), (42, REST)], "tail_tip": [(0, REST), (14, (-4, 0, 0)), (28, (-16, 0, 0)), (42, REST)],
})

# Asleep on its belly, curled to its left with its chin on the ground. Its flanks rise and sink.
DOWN, TILT = (-0.06, -0.90, 0.10), (-5, 0, 4)
FOLDED = {"hand_l": (-0.10, 0, -0.62), "hand_r": (0.02, 0, -0.62), "foot_l": (-0.22, 0, -0.50), "foot_r": (0.26, 0, -0.46)}
SLEEPING = {
    "body": DOWN, "lean": TILT, "hips": (-3, -22, 3), "chest": (9, 24, 3), "head": (3, 36, 16), "jaw": (3, 0, 0),
    **FOLDED, "ear_l": (-8, 0, 16), "ear_r": (-8, 0, -16), "tail_root": (52, -30, 0), "tail_tip": (24, -34, 0),
}


def asleep(frame, **other):
    """Keys of every part for a frame in which it sleeps."""
    return {part: (frame, place) for part, place in (SLEEPING | other).items()}


def moved(*moments):
    """The keys of a move from what every part does at its moments. A part that a moment leaves out runs through."""
    return {part: [moment[part] for moment in moments if part in moment] for part in dict.fromkeys(part for moment in moments for part in moment)}


BREATHS = 270
SLEEP = Keyed(BREATHS, loop=True, main=list(range(0, BREATHS, 27)) + [BREATHS], keys={part: [(0, place)] for part, place in SLEEPING.items()} | {
    "body": swaying(BREATHS, DOWN, (0, 0.022, 0), 1, 0, 9), "lean": swaying(BREATHS, TILT, (0.8, 0, 0.6), 1, 0.05, 9),
    "chest": swaying(BREATHS, SLEEPING["chest"], (1.4, 0, 0), 1, 0.05, 9), "hips": swaying(BREATHS, SLEEPING["hips"], (-1.2, 0, 0), 1, 0.12, 9),
    "head": swaying(BREATHS, SLEEPING["head"], (-0.6, 0, 0), 1, 0.12, 9), "jaw": swaying(BREATHS, SLEEPING["jaw"], (1.5, 0, 0), 1, 0.4, 9),
    "ear_r": [(0, SLEEPING["ear_r"]), (150, SLEEPING["ear_r"]), (156, (-14, 0, -26)), (162, SLEEPING["ear_r"]), (168, (-12, 0, -22)), (178, SLEEPING["ear_r"])],
})


# Somebody was loud. It lifts its head, looks for them with its eyes shut, chews, and lets the chin drop again.
STIR = Keyed(156, main=[0, 20, 44, 70, 96, 112, 124, 156], keys=moved(
    asleep(0),
    {"body": (22, (-0.05, -0.85, 0.10)), "lean": (24, (0, 0, 3)), "chest": (22, (12, 18, 1)), "ear_l": (8, (12, 0, 4)), "ear_r": (10, (12, 0, -4)), "hips": (30, (-3, -20, 2))},
    {"head": (26, (17, 22, 4)), "jaw": (34, (1, 0, 0)), "ear_l": (30, (4, 0, 20)), "ear_r": (36, (14, 0, -2)), "chest": (52, (13, 12, 0)), "tail_tip": (30, (24, -10, 0))},
    {"head": (56, (18, 2, -6)), "jaw": (54, (-9, 0, 0)), "ear_l": (52, (14, 0, 0)), "ear_r": (60, (2, 0, -22)), "tail_tip": (56, (24, -40, 0))},
    {"head": (82, (15, 14, 0)), "jaw": (64, (3, 0, 0)), "chest": (86, (11, 18, 1)), "body": (90, (-0.05, -0.86, 0.10)), "lean": (90, (-1, 0, 3)), "hips": (90, (-3, -21, 3))},
    {"jaw": (74, (-8, 0, 0)), "ear_l": (90, (6, 0, 10)), "ear_r": (94, (4, 0, -10))}, {"jaw": (84, (3, 0, 0))},
    {part: (116, SLEEPING[part]) for part in ("head", "chest")} | {"body": (120, (-0.06, -0.925, 0.10)), "jaw": (118, (-5, 0, 0))},
    {"head": (122, (6, 36, 16)), "jaw": (126, (3, 0, 0))}, {"head": (130, SLEEPING["head"])},
    asleep(156)))


# It comes up on its forelegs first, then the rump follows, and it shakes the sleep out of its mane.
def rising(last, at):
    """From asleep to standing. [at] says when each of the four stages is reached."""
    up, half, high, stands = at
    return moved(
        asleep(0),
        {"head": (up, (16, 12, 2)), "ear_l": (up - 4, (14, 0, 0)), "ear_r": (up - 4, (14, 0, 0)), "jaw": (up, (-6, 0, 0)), "chest": (up, (12, 10, 0)), "body": (up, (-0.03, -0.78, 0.12)), "lean": (up, (3, 0, 2)), "hand_l": (up, FOLDED["hand_l"]), "hand_r": (up, FOLDED["hand_r"])},
        {"body": (half, (0, -0.48, 0.14)), "lean": (half, (13, 0, 0)), "chest": (half, (5, 2, 0)), "hips": (half, (2, -6, 0)), "head": (half, (4, 2, 0)), "foot_l": (half - 4, FOLDED["foot_l"]), "foot_r": (half + 2, FOLDED["foot_r"]),
         "hand_l": (half - 8, (-0.06, 0.10, -0.40)), "hand_r": (half - 2, (0.02, 0, -0.62)), "tail_root": (half, (10, -8, 0))},
        {"body": (high, (0, -0.16, -0.02)), "lean": (high, (-5, 0, 0)), "hips": (high, (4, 0, 0)), "head": (high, (-6, 0, 0)), "hand_l": (half, REST), "hand_r": (half + 8, (0.02, 0.12, -0.30)), "foot_l": (half + 4, (-0.12, 0.10, -0.20)), "foot_r": (high - 2, (0.12, 0.10, -0.16)), "tail_root": (high, (-14, 10, 0))},
        {"hand_r": (half + 14, REST), "foot_l": (half + 12, REST), "foot_r": (high + 6, REST), "head": (high + 6, (-4, 14, 12)), "chest": (high, (-3, 0, 3)), "ear_l": (high + 8, (-6, 0, 18)), "ear_r": (high + 8, (6, 0, -4))},
        {"head": (high + 12, (-2, -14, -12)), "chest": (high + 9, (-3, 0, -3)), "ear_l": (high + 14, (6, 0, 4)), "ear_r": (high + 14, (-6, 0, -18))}, {"head": (high + 18, (0, 8, 7)), "chest": (high + 16, (-2, 0, 1))},
        {part: (stands, REST) for part in SLEEPING if part not in ("hand_l", "hand_r", "foot_l", "foot_r")}, {part: (last, REST) for part in SLEEPING})


RISE = Keyed(102, main=[0, 14, 32, 40, 54, 66, 78, 102], keys=rising(102, (14, 34, 58, 92)))


# The same the other way round, slower and without the shaking.
TIRED = 132
LIE_DOWN = Keyed(TIRED, main=[0, 24, 48, 72, 84, 100, TIRED], keys=moved(
    {part: (0, REST) for part in SLEEPING},
    {"hand_l": (12, REST), "hand_r": (26, REST), "foot_l": (40, REST), "foot_r": (56, REST), "head": (30, (-12, 10, 2)), "ear_l": (20, (-4, 0, 8)), "ear_r": (20, (-4, 0, -8))},
    {"hand_l": (22, (-0.05, 0.12, -0.34)), "hand_r": (36, (0.02, 0.12, -0.34)), "foot_l": (50, (-0.12, 0.10, -0.26)), "foot_r": (66, (0.14, 0.10, -0.24)), "body": (50, (0, -0.36, 0.02)), "lean": (50, (-7, 0, 0)), "chest": (54, (1, 6, 0)), "hips": (54, (2, -6, 0))},
    {"hand_l": (32, FOLDED["hand_l"]), "hand_r": (46, FOLDED["hand_r"]), "foot_l": (60, FOLDED["foot_l"]), "foot_r": (76, FOLDED["foot_r"]), "body": (82, (-0.04, -0.80, 0.12)), "lean": (82, (3, 0, 2)), "head": (84, (10, 18, 6)), "jaw": (70, (-10, 0, 0))},
    {"body": (94, (-0.06, -0.93, 0.10)), "lean": (96, TILT), "chest": (100, SLEEPING["chest"]), "hips": (100, SLEEPING["hips"]), "tail_root": (92, (52, -30, 0)), "tail_tip": (92, (24, 10, 0))},
    {"head": (112, (5, 36, 16)), "jaw": (108, (-4, 0, 0)), "body": (106, DOWN)},
    asleep(TIRED)))

MOVES = {"ready": READY, "walk": WALKING, "run": RUNNING, "swipe": SWIPE, "toss": TOSS, "breath": BREATH, "charge": CHARGE, "roar": ROAR, "dazed": DAZED, "defeat": DEFEAT, "fall": FALL, "climb": CLIMB, "sleep": SLEEP, "stir": STIR, "rise": RISE, "lie_down": LIE_DOWN}
