"""How the Palimpsest moves. Wrapped up it is blind: it feels its way, turns its ears, and runs with its head down at
whatever it heard. Torn loose it sees, and hunts like what it is. See kit/moves/prowling.py for what the parts mean.
Lengths are real ones: it stands a metre and a half tall. Its jaws stay shut while they are tied."""
from characters.palimpsest import BODY
from characters.shedding import bared, titled
from kit.moves.pace import GALLOP, WALK, Pace, joined, rounds
from kit.moves.poses import HIT, REST, Keyed
from kit.moves.prowling import both, carried, swaying


def lying(paw, body, lean, further=(0, 0, 0)):
    """Where a paw is that goes wherever the trunk does."""
    return carried(BODY, paw, body, lean, further)[0]


def shifting(last, middle, aside, up, breaths, late=0.0, step=4):
    """The trunk goes from side to side once in a round, and up and down more often."""
    ways, rises = swaying(last, middle, (aside, 0, 0), 1, late, step), swaying(last, middle, (0, up, 0), breaths, late, step)
    return [(frame, (way[0], rise[1], middle[2])) for (frame, way), (_frame, rise) in zip(ways, rises)]


# It cannot see, so it holds its head low and aside, and listens now with one ear and now with the other.
ROUND = 240
READY = Keyed(ROUND, loop=True, keys={
    "body": swaying(ROUND, (0, -0.05, 0.02), (0, 0.008, 0), 3), "lean": [(0, (-1, 0, 0))], "chest": swaying(ROUND, (-2, 0, 0), (1.0, 1.0, 0), 3, 0.05), "hips": swaying(ROUND, (2, 0, 0), (0, 1.5, 1.0), 1, 0.05),
    "head": [(0, (2, 9, 5)), (70, (3, 12, 9)), (84, (2, 11, 8)), (100, (4, -10, -7)), (176, (3, -13, -10)), (196, (1, -8, -5))], "jaw": swaying(ROUND, (0, 0, 0), (0.8, 0, 0), 3, 0.1),
    "hand_l": [(0, (-0.03, 0, -0.13))], "hand_r": [(0, (0.03, 0, 0.08))], "foot_l": [(0, (-0.04, 0, 0.12))], "foot_r": [(0, (0.04, 0, -0.10))],
    "ear_l": [(0, (8, 0, 0)), (34, (8, 0, 0)), (40, (-12, 0, 12)), (52, (-10, 0, 10)), (60, (8, 0, 0)), (90, (14, 0, 0)), (110, (2, 0, 4))], "ear_r": [(0, (8, 0, 0)), (90, (8, 0, 0)), (112, (-14, 0, -14)), (128, (-12, 0, -10)), (134, (4, 0, 0)), (140, (-14, 0, -14)), (170, (-12, 0, -12)), (190, (8, 0, 0))],
    "tail_root": swaying(ROUND, (0, 5, 0), (0, 5, 0), 2), "tail_tip": swaying(ROUND, (0, 8, 0), (0, 8, 0), 2, 0.12),
})

# Each paw feels for the ground before it steps on it, and the nose goes from side to side.
STEPS = 48
FEELING = Pace(stride=1.15, last=STEPS, lands=WALK, stance=0.66, lift=(0.17, 0.11), highest=0.55, push=30, kick=12, toes=10).keyed({
    "body": shifting(STEPS, (0, -0.07, 0), 0.034, 0.012, 2, 0.05, 3), "lean": swaying(STEPS, (-2, 0, 0), (0.6, 0, 1.6), 1, 0.05, 3),
    "hips": swaying(STEPS, (2, 0, 0), (0, 5, 3.0), 1, 0.30, 3), "chest": swaying(STEPS, (-2, 0, 0), (0, -5, -3.0), 1, 0.33, 3),
    "head": swaying(STEPS, (-3, 0, 0), (0, 13, 6), 1, 0.10, 3), "jaw": [(0, (0, 0, 0))], **both("ear", swaying(STEPS, (0, 0, -8), (8, 0, 0), 2, 0.2, 3)),
    "tail_root": swaying(STEPS, (-6, 0, 0), (0, 8, 0), 1, 0.40, 3), "tail_tip": swaying(STEPS, (-6, 0, 0), (0, 12, 0), 1, 0.52, 3),
})


def leaping(low, head, jaw, ear):
    """The trunk in a gallop: it folds while the hind paws come forward, and opens when they push."""
    return {
        "body": [(0, (0, low, 0)), (5, (0, low - 0.04, 0)), (11, (0, low + 0.05, -0.06)), (16, (0, low - 0.02, -0.03)), (21, (0, low - 0.03, 0)), (27, (0, low + 0.13, 0.03))],
        "lean": [(0, (-5, 0, 0)), (6, (4, 0, 0)), (11, (6, 0, 0)), (17, (-4, 0, 0)), (22, (-9, 0, 0)), (27, (-9, 0, 0))],
        "hips": [(0, (14, 0, 0)), (6, (-2, 0, 0)), (11, (-13, 0, 0)), (17, (-6, 0, 0)), (23, (13, 0, 0)), (28, (20, 0, 0))], "chest": [(0, (-8, 0, 0)), (6, (2, 0, 0)), (11, (8, 0, 0)), (17, (3, 0, 0)), (23, (-9, 0, 0)), (28, (-11, 0, 0))],
        "head": [(0, (head + 4, 0, 0)), (12, (head - 4, 0, 0)), (25, (head + 7, 0, 0))], "jaw": [(0, (jaw, 0, 0)), (11, (jaw * 1.4, 0, 0)), (22, (jaw, 0, 0))], **both("ear", [(0, (ear, 0, 0)), (11, (ear + 8, 0, 0)), (22, (ear - 4, 0, 0))]),
        "tail_root": [(0, (-22, 0, 0)), (9, (-6, 0, 0)), (18, (-20, 0, 0)), (26, (-32, 0, 0))], "tail_tip": [(4, (-8, 0, 0)), (14, (14, 0, 0)), (24, (-12, 0, 0))],
    }


LEAPS = 32
BLIND = Pace(stride=2.9, last=LEAPS, lands=GALLOP, stance=0.24, lift=(0.30, 0.18), highest=0.42, push=34, kick=8, toes=6, ahead=(0.40, 0.46)).keyed(leaping(-0.10, -8, 0.0, 14))

# It has heard something. The ears go there, the head goes down, and it scrapes the ground once and runs.
STARTS, STRIDES = 60, 24
STOPS = STARTS + 2 * STRIDES
STORMING = Pace(stride=5.6, last=STRIDES, lands=GALLOP, stance=0.17, lift=(0.34, 0.22), highest=0.40, push=34, kick=8, toes=6, ahead=(0.46, 0.52)).keyed({
    part: [(round(frame * STRIDES / LEAPS), value) for frame, value in keys] for part, keys in leaping(-0.13, -5, 0.0, 26).items()})
CHARGE = Keyed(168, blows=[STARTS], main=[0, 12, 24, 34, 46, *range(STARTS, STOPS, 4), STOPS, STOPS + 6, STOPS + 16, STOPS + 32, 168], keys=joined({
    "body": [(0, REST), (12, (0, -0.04, 0.04)), (26, (-0.04, -0.14, 0.12)), (40, (-0.05, -0.18, 0.18)), (STARTS - 4, (0, -0.30, 0.20))], "lean": [(0, REST), (26, (-3, 0, 2)), (STARTS - 4, (-5, 0, 0))],
    "hips": [(0, REST), (30, (5, 0, 0)), (STARTS - 4, (12, 0, 0))], "chest": [(0, REST), (30, (-4, 0, 0)), (STARTS - 4, (-8, 0, 0))],
    "head": [(0, REST), (8, (16, -6, -4)), (18, (18, 0, 0)), (32, (-4, 0, 0)), (STARTS - 4, (0, 0, 0))], "jaw": [(0, REST), (STARTS - 4, REST)], **both("ear", [(0, REST), (7, (-22, 0, -4)), (24, (-22, 0, -4)), (44, (20, 0, 0)), (STARTS - 4, (26, 0, 0))]),
    "hand_r": [(0, REST), (18, REST), (25, (0.03, 0.26, -0.32)), (30, (0.03, 0, -0.42), HIT), (38, (0.03, 0, 0.14)), (46, (0.03, 0.18, 0.0)), (52, (0.03, 0, -0.06)), (STARTS - 4, (0.03, 0, -0.06))], "sole_hand_r": [(0, REST), (18, REST), (25, (-18, 0, 0)), (30, (4, 0, 0)), (38, (-34, 0, 0)), (46, (-26, 0, 0)), (52, REST), (STARTS - 4, (-14, 0, 0))],
    "hand_l": [(0, REST), (STARTS - 4, REST)], "sole_hand_l": [(0, REST), (STARTS - 8, REST), (STARTS - 3, (-20, 0, 0))],
    "foot_l": [(0, REST), (STARTS - 4, REST)], "sole_foot_l": [(0, REST), (STARTS - 12, REST), (STARTS - 4, (-14, 0, 0))], "foot_r": [(0, REST), (STARTS - 4, REST)], "sole_foot_r": [(0, REST), (STARTS - 12, REST), (STARTS - 4, (-18, 0, 0))],
    "tail_root": [(0, REST), (14, (20, 0, 0)), (40, (-16, 0, 0)), (STARTS - 4, (-28, 0, 0))], "tail_tip": [(0, REST), (18, (18, 0, 0)), (44, (-10, 0, 0)), (STARTS - 4, (-14, 0, 0))],
}, rounds(STORMING, STARTS, 2), {
    "body": [(STOPS + 6, (0, -0.20, -0.28), HIT), (STOPS + 14, (0, -0.22, -0.32)), (STOPS + 28, (0, -0.16, -0.10)), (168, REST)], "lean": [(STOPS + 6, (-6, 0, 0), HIT), (STOPS + 14, (-7, 0, 0)), (STOPS + 30, (0, 0, 0)), (168, REST)],
    "hips": [(STOPS + 6, (14, 0, 0)), (STOPS + 16, (12, 0, 0)), (168, REST)], "chest": [(STOPS + 6, (-3, 0, 0)), (STOPS + 16, (-6, 0, 0)), (168, REST)],
    "head": [(STOPS + 6, (0, 0, 0)), (STOPS + 18, (4, 0, 0)), (STOPS + 28, (6, 16, 10)), (STOPS + 38, (4, -14, -10)), (168, REST)], "jaw": [(STOPS + 6, REST), (168, REST)], **both("ear", [(STOPS + 8, (0, 0, 0)), (STOPS + 24, (-18, 0, -8)), (STOPS + 44, (-14, 0, -8)), (168, REST)]),
    **both("hand", [(STOPS + 5, (0.07, 0, -0.60), HIT), (STOPS + 28, (0.07, 0, -0.60)), (STOPS + 38, (0.04, 0.14, -0.28)), (STOPS + 47, REST), (168, REST)]), **both("sole_hand", [(STOPS + 5, REST), (STOPS + 28, REST), (STOPS + 37, (-26, 0, 0)), (STOPS + 47, REST)]),
    **both("foot", [(STOPS + 8, (0.05, 0, -0.30), HIT), (STOPS + 34, (0.05, 0, -0.30)), (STOPS + 43, (0.03, 0.10, -0.12)), (STOPS + 52, REST), (168, REST)]), **both("sole_foot", [(STOPS + 8, REST), (STOPS + 34, REST), (STOPS + 42, (-20, 0, 0)), (STOPS + 52, REST)]),
    "tail_root": [(STOPS + 8, (-40, 0, 0)), (STOPS + 26, (6, 0, 0)), (168, REST)], "tail_tip": [(STOPS + 12, (-20, 0, 0)), (STOPS + 32, (10, 0, 0)), (168, REST)],
}))

# Something is right beside it. It rears up and beats about itself, one paw after the other, without knowing where.
FIRST, SECOND = 42, 66
LASH = Keyed(108, blows=[FIRST, SECOND], main=[0, 12, 26, 36, FIRST, 48, 56, 61, SECOND, 74, 88, 108], keys={
    "body": [(0, REST), (12, (0, -0.12, 0.10)), (30, (-0.12, 0.10, 0.20)), (FIRST, (0.02, 0.0, 0.0), HIT), (49, (0.12, 0.0, 0.0)), (57, (0.12, 0.06, 0.06)), (SECOND, (-0.02, -0.02, -0.12), HIT), (76, (-0.08, -0.14, -0.14)), (90, (-0.03, -0.10, -0.06)), (108, REST)],
    "lean": [(0, REST), (12, (-3, 0, 0)), (30, (17, -16, 6)), (FIRST, (12, 18, -4), HIT), (50, (10, 27, -7)), (57, (14, 26, -7)), (SECOND, (6, -20, 4), HIT), (76, (-4, -28, 6)), (90, (-3, -10, 2)), (108, REST)],
    "hips": [(0, REST), (30, (-4, 6, 0)), (FIRST, (-3, -5, 0)), (57, (-3, -6, 0)), (SECOND, (0, 6, 0)), (108, REST)], "chest": [(0, REST), (30, (8, -14, -4)), (FIRST, (5, 16, 4), HIT), (50, (5, 22, 5)), (57, (8, 18, 4)), (SECOND, (2, -18, -4), HIT), (76, (-4, -24, -5)), (108, REST)],
    "head": [(0, REST), (8, (14, 10, 8)), (30, (14, 14, -6)), (FIRST, (12, 0, 6)), (52, (12, -12, 8)), (SECOND, (12, 6, -6)), (78, (8, 14, -8)), (108, REST)], "jaw": [(0, REST), (30, (-3, 0, 0)), (80, (-3, 0, 0)), (108, REST)], **both("ear", [(0, REST), (6, (-20, 0, -10)), (28, (22, 0, 0)), (78, (22, 0, 0)), (108, REST)]),
    "hand_r": [(0, REST), (13, REST), (22, (0.24, 0.50, 0.10)), (32, (0.56, 0.98, 0.16)), (37, (0.56, 1.00, -0.40)), (FIRST, (-0.10, 0.76, -0.98), HIT), (47, (-0.62, 0.48, -0.72)), (56, (-0.24, 0.44, -0.40)), (SECOND, (0.22, 0.24, -0.10)), (73, (0.10, 0, -0.18), HIT), (90, (0.10, 0, -0.18)), (96, (0.06, 0.08, -0.04)), (102, REST), (108, REST)],
    "sole_hand_r": [(0, REST), (13, (-16, 0, 0)), (22, (-36, 0, 0)), (32, (10, -18, -18)), (37, (28, -8, 18)), (FIRST, (18, 32, 32), HIT), (48, (-6, 38, 16)), (60, (-24, 10, 0)), (73, REST), (90, REST), (96, (-22, 0, 0)), (102, REST)],
    "hand_l": [(0, REST), (17, REST), (28, (-0.10, 0.34, 0.06)), (FIRST, (-0.24, 0.62, 0.0)), (52, (-0.56, 1.00, 0.04)), (60, (-0.56, 1.02, -0.46)), (SECOND, (0.10, 0.70, -1.06), HIT), (71, (0.56, 0.36, -0.80)), (78, (0.34, 0, -0.52), HIT), (88, (0.34, 0, -0.52)), (96, (0.14, 0.13, -0.32)), (104, REST), (108, REST)],
    "sole_hand_l": [(0, REST), (17, REST), (28, (-30, 0, 0)), (52, (10, 18, 18)), (60, (28, 8, -18)), (SECOND, (18, -32, -32), HIT), (72, (-6, -38, -16)), (78, (0, -22, 0)), (88, (0, -22, 0)), (96, (-24, -10, 0)), (104, REST)],
    "sole_foot_l": [(0, REST), (30, REST), (46, (-16, 0, 0)), (60, REST), (72, (-24, 0, 0)), (100, REST)], "sole_foot_r": [(0, REST), (30, REST), (46, (-20, 0, 0)), (60, (-8, 0, 0)), (72, (-16, 0, 0)), (100, REST)],
    "tail_root": [(0, REST), (28, (10, 20, 0)), (50, (0, -24, 0)), (74, (0, 22, 0)), (108, REST)], "tail_tip": [(0, REST), (34, (6, 22, 0)), (56, (0, -28, 0)), (80, (0, 24, 0)), (108, REST)],
})

# Staggered: its legs hold it up somehow, and the head swings after the rest.
DAZE = 126


def reeling(jaw, head=-6.0):
    return Keyed(DAZE, loop=True, main=list(range(0, DAZE + 1, 14)), keys={
        "body": swaying(DAZE, (0, -0.18, 0.04), (0.10, 0, 0.025), 1), "lean": swaying(DAZE, (-5, 0, 0), (1.5, 0, -6), 1, 0.04), "hips": swaying(DAZE, (6, 0, 0), (0, 6, -4), 1, 0.10), "chest": swaying(DAZE, (-6, 0, 0), (0, -5, -5), 1, 0.14),
        "head": swaying(DAZE, (head, 0, 0), (3, 14, -11), 1, 0.24), "jaw": swaying(DAZE, (jaw, 0, 0), (jaw * 0.25, 0, 0), 1, 0.30), **both("ear", swaying(DAZE, (20, 0, 12), (6, 0, 0), 1, 0.35)),
        **both("hand", [(0, (0.10, 0, -0.08))]), **both("foot", [(0, (0.09, 0, 0.04))]), "tail_root": swaying(DAZE, (12, 0, 0), (0, 10, 0), 1, 0.25), "tail_tip": swaying(DAZE, (4, 0, 0), (0, 16, 0), 1, 0.40)})


# Its front legs give way, and it falls over onto its left side.
LIES, SIDE = (-0.06, -0.33, 0.04), (0, 5, 82)


def falling_over(jaw):
    return Keyed(84, main=[0, 12, 24, 36, 48, 54, 62, 84], keys={
        "body": [(0, REST), (12, (0.04, -0.16, 0.08)), (26, (0.02, -0.20, 0.00)), (38, (-0.03, -0.32, 0.02)), (49, LIES, HIT), (54, (-0.06, -0.29, 0.04)), (61, LIES), (84, LIES)],
        "lean": [(0, REST), (12, (5, 0, -4)), (26, (-8, 3, 12)), (38, (-4, 5, 48)), (49, SIDE, HIT), (54, (0, 5, 78)), (61, SIDE), (84, SIDE)],
        "hips": [(0, REST), (26, (-6, 0, 0)), (49, (2, -6, 0)), (84, (4, -8, 0))], "chest": [(0, REST), (12, (10, 0, 0)), (28, (-8, 0, 0)), (49, (0, 4, 0)), (84, (0, 6, 0))],
        "head": [(0, REST), (12, (24, 8, 0)), (26, (18, 0, -8)), (40, (8, 0, -20)), (53, (4, -4, 6), HIT), (60, (6, -3, 2)), (68, (4, -4, 5)), (84, (4, -4, 5))], "jaw": [(0, REST), (12, (jaw, 0, 0)), (32, (jaw * 0.4, 0, 0)), (53, (jaw * 0.1, 0, 0)), (64, (jaw * 0.4, 0, 0)), (84, (jaw * 0.36, 0, 0))],
        **both("ear", [(0, REST), (14, (30, 0, 0)), (54, (2, 0, 0)), (64, (14, 0, 0)), (84, (12, 0, 0))]), "tail_root": [(0, REST), (16, (-24, 0, 0)), (42, (-14, 0, 0)), (58, (2, 0, 0)), (84, (2, 0, 0))], "tail_tip": [(0, REST), (22, (-20, 0, 0)), (50, (-14, 0, 0)), (66, (0, 0, 0)), (84, (0, 0, 0))],
        **{paw: [(0, REST), (18 + late, REST), (35 + late, lying(paw, (-0.04, -0.32, 0.02), (0, 5, 40), further)), (51, lying(paw, LIES, SIDE, further)), (84, lying(paw, LIES, SIDE, rest))]
           for paw, late, further, rest in (("hand_l", 0, (0.46, 0.24, -0.08), (0.34, 0.22, 0.02)), ("hand_r", 3, (0, 0.18, -0.22), (0, 0.16, -0.12)), ("foot_l", 4, (0.34, 0.20, 0.04), (0.26, 0.18, 0.12)), ("foot_r", 1, (0, 0.12, 0.12), (0, 0.10, 0.18)))},
        **{f"sole_{paw}": [(0, REST), (20, REST), (37, (-20, 5, 40)), (51, (-28, 5, 82)), (84, (-32, 5, 82))] for paw in ("hand_l", "hand_r", "foot_l", "foot_r")}})


# In the air the legs look for the ground.
DROP = 44


def dropping(jaw):
    return Keyed(DROP, loop=True, main=[*range(0, DROP, 5), DROP], keys={
        "body": [(0, (0, 0.14, 0))], "lean": swaying(DROP, (-6, 0, 0), (1.5, 0, 2), 1), "hips": [(0, (-6, 0, 0))], "chest": [(0, (4, 0, 0))], "head": swaying(DROP, (8, 0, 0), (2, 0, 0), 1, 0.2), "jaw": [(0, (jaw, 0, 0))], **both("ear", swaying(DROP, (-8, 0, -8), (5, 0, 0), 2)),
        **{paw: swaying(DROP, place, (0, 0.045, 0.07), 1, late) for paw, place, late in (("hand_l", (-0.04, 0.07, -0.18), 0.0), ("hand_r", (0.04, 0.07, -0.18), 0.5), ("foot_l", (-0.04, 0.05, 0.18), 0.3), ("foot_r", (0.04, 0.05, 0.18), 0.8))},
        **{f"sole_{paw}": [(0, (-26, 0, 0))] for paw in ("hand_l", "hand_r", "foot_l", "foot_r")}, "tail_root": swaying(DROP, (-22, 0, 0), (0, 6, 0), 1), "tail_tip": swaying(DROP, (-10, 0, 0), (0, 12, 0), 1, 0.24)})


## About to leap, with its jaws wide open.
PANT = 150
READY_BARE = Keyed(PANT, loop=True, keys={
    "body": swaying(PANT, (0, -0.13, 0.05), (0, 0.010, 0), 3), "lean": [(0, (-5, 0, 0))], "chest": swaying(PANT, (-3, -3, 0), (1.4, 0, 0), 3, 0.05), "hips": swaying(PANT, (4, 3, 0), (0, 1.5, 1.0), 1, 0.05),
    "head": [(0, (4, -4, -3)), (50, (5, -1, 0)), (100, (3, -6, -5))], "jaw": swaying(PANT, (-30, 0, 0), (4, 0, 0), 3, 0.1),
    "hand_l": [(0, (-0.06, 0, 0.10))], "hand_r": [(0, (0.06, 0, -0.24))], "foot_l": [(0, (-0.05, 0, -0.12))], "foot_r": [(0, (0.05, 0, 0.14))],
    **both("ear", [(0, (24, 0, 0))]), "tail_root": swaying(PANT, (24, 8, 0), (0, 10, 0), 1), "tail_tip": swaying(PANT, (16, 10, 0), (0, 14, 0), 1, 0.12),
})
HELD = {part: keys[0][1] for part, keys in READY_BARE.keys.items()} ## how it stands once it is out

# It claws at what is tied around its head, rises, and tears itself out of it.
FREED, UPRIGHT = 60, ((0, 0.26, 0.26), (34, 0, 0))
TEAR = Keyed(108, blows=[FREED], main=[0, 10, 20, 28, 36, 44, 52, FREED, 68, 80, 94, 108], keys={
    "body": [(0, REST), (12, (0.04, -0.20, 0.08)), (34, (-0.04, -0.22, 0.10)), (50, (0, 0.10, 0.22)), (FREED, UPRIGHT[0], HIT), (72, UPRIGHT[0]), (84, (0, -0.10, -0.02), HIT), (92, (0, -0.22, 0.02)), (108, HELD["body"])],
    "lean": [(0, REST), (12, (-5, 0, 0)), (34, (-5, 0, 0)), (50, (22, 0, 0)), (FREED, UPRIGHT[1], HIT), (72, (35, 0, 0)), (84, (-6, 0, 0), HIT), (108, HELD["lean"])],
    "hips": [(0, REST), (34, (6, 0, 0)), (FREED, (-8, 0, 0)), (72, (-8, 0, 0)), (86, (10, 0, 0)), (108, HELD["hips"])], "chest": [(0, REST), (18, (-6, 10, 5)), (30, (-6, -10, -5)), (40, (-4, 8, 4)), (50, (2, -6, 0)), (FREED, (12, 0, 0), HIT), (74, (10, 0, 0)), (86, (-8, 0, 0)), (108, HELD["chest"])],
    "head": [(0, REST), (14, (-4, 22, 18)), (22, (-3, -20, -18)), (30, (-4, 22, 18)), (38, (-2, -20, -16)), (46, (0, 16, 12)), (52, (8, -8, -6)), (FREED, (30, 0, 0), HIT), (74, (30, 0, 0)), (86, (0, 0, 0)), (108, HELD["head"])],
    "jaw": [(0, REST), (50, (-2, 0, 0)), (FREED, (-52, 0, 0), HIT), (66, (-46, 0, 0)), (74, (-54, 0, 0)), (86, (-24, 0, 0)), (108, HELD["jaw"])], **both("ear", [(0, REST), (14, (30, 0, 10)), (50, (30, 0, 10)), (FREED, (10, 0, 0)), (86, (36, 0, 0)), (108, (24, 0, 0))]),
    "hand_r": [(0, REST), (8, REST), (16, (-0.06, 0.40, -0.44)), (23, (-0.10, 0.16, -0.60)), (31, (-0.06, 0.44, -0.44)), (39, (-0.10, 0.20, -0.62)), (50, (0.20, 0.50, -0.20)), (FREED, lying("hand_r", *UPRIGHT, (0.34, 0.24, -0.30)), HIT), (72, lying("hand_r", *UPRIGHT, (0.30, 0.20, -0.34))), (85, (0.06, 0, -0.30), HIT), (96, (0.06, 0, -0.30)), (102, (0.06, 0.05, -0.27)), (108, HELD["hand_r"])],
    "sole_hand_r": [(0, REST), (8, (-14, 0, 0)), (16, (16, 24, 0)), (23, (-16, 30, 0)), (31, (16, 24, 0)), (39, (-16, 30, 0)), (52, (-10, 0, 0)), (FREED, (8, -10, 0)), (74, (12, 0, 0)), (85, REST), (96, REST), (102, (-10, 0, 0)), (108, REST)],
    "hand_l": [(0, REST), (39, REST), (50, (-0.16, 0.40, -0.16)), (FREED, lying("hand_l", *UPRIGHT, (-0.34, 0.24, -0.20)), HIT), (72, lying("hand_l", *UPRIGHT, (-0.30, 0.20, -0.24))), (83, (-0.06, 0, -0.20), HIT), (90, (-0.06, 0, -0.20)), (97, (-0.06, 0.08, -0.04)), (104, HELD["hand_l"]), (108, HELD["hand_l"])],
    "sole_hand_l": [(0, REST), (38, REST), (47, (-30, 0, 0)), (FREED, (8, 10, 0)), (74, (12, 0, 0)), (83, REST), (90, REST), (97, (-24, 0, 0)), (104, REST)],
    "foot_l": [(0, REST), (18, REST), (24, (-0.05, 0.07, 0.0)), (30, HELD["foot_l"]), (108, HELD["foot_l"])], "sole_foot_l": [(0, REST), (18, (-10, 0, 0)), (30, REST)], "foot_r": [(0, REST), (30, REST), (36, (0.05, 0.07, 0.02)), (42, HELD["foot_r"]), (108, HELD["foot_r"])], "sole_foot_r": [(0, REST), (30, (-10, 0, 0)), (42, REST)],
    "tail_root": [(0, REST), (20, (-20, 14, 0)), (32, (-20, -14, 0)), (FREED, (-6, 0, 0)), (86, (-10, 0, 0)), (108, HELD["tail_root"])], "tail_tip": [(0, REST), (24, (-10, 20, 0)), (36, (-10, -20, 0)), (66, (-10, 0, 0)), (92, (-10, 0, 0)), (108, HELD["tail_tip"])],
})

# What it sees it stalks, low and level, and never looks away.
STALKS = 38
PROWL = Pace(stride=1.50, last=STALKS, lands=WALK, stance=0.62, lift=(0.17, 0.12), push=34, kick=14, toes=3).keyed({
    "body": shifting(STALKS, (0, -0.16, 0), 0.030, 0.012, 2, 0.05, 2), "lean": swaying(STALKS, (-4, 0, 0), (0.6, 0, 1.8), 1, 0.05, 2), "hips": swaying(STALKS, (3, 0, 0), (0, 7, 3.5), 1, 0.30, 2), "chest": swaying(STALKS, (-3, 0, 0), (0, -6, -3.5), 1, 0.33, 2),
    "head": swaying(STALKS, (6, 0, 0), (0.8, 0, 0), 2, 0.2, 2), "jaw": swaying(STALKS, (-18, 0, 0), (4, 0, 0), 2, 0.3, 2), **both("ear", [(0, (24, 0, 0))]), "tail_root": swaying(STALKS, (10, 0, 0), (0, 9, 0), 1, 0.40, 2), "tail_tip": swaying(STALKS, (6, 0, 0), (0, 16, 0), 1, 0.56, 2),
})
HUNT = Pace(stride=3.8, last=LEAPS, lands=GALLOP, stance=0.21, lift=(0.29, 0.18), highest=0.40, push=34, kick=6, toes=6, ahead=(0.40, 0.48)).keyed(leaping(-0.13, 2, -16.0, 26))

# The head goes in, the jaws shut, and what they hold is shaken.
BITES = 32
BITE = Keyed(78, blows=[BITES], main=[0, 10, 22, 27, BITES, 40, 48, 58, 78], keys={
    "body": [(0, REST), (12, (0, -0.15, 0.12)), (23, (0, -0.16, 0.13)), (BITES, (0, -0.10, -0.32), HIT), (42, (0.03, -0.14, -0.26)), (52, (-0.02, -0.14, -0.14)), (78, REST)], "lean": [(0, REST), (22, (3, 0, 0)), (BITES, (-3, 0, 0), HIT), (44, (-4, 0, 0)), (78, REST)],
    "hips": [(0, REST), (22, (8, 0, 0)), (BITES, (-8, 0, 0)), (78, REST)], "chest": [(0, REST), (22, (6, 0, 0)), (BITES, (-3, 0, 0), HIT), (41, (-2, -10, 0)), (48, (-2, 9, 0)), (78, REST)],
    "head": [(0, REST), (22, (21, 0, 0)), (BITES, (2, 0, 0), HIT), (40, (2, -20, -18)), (47, (4, 20, 16)), (55, (4, -6, -4)), (78, REST)], "jaw": [(0, REST), (22, (-50, 0, 0)), (28, (-54, 0, 0)), (BITES, (-8, 0, 0), HIT), (50, (-8, 0, 0)), (62, (-26, 0, 0)), (78, REST)],
    "hand_l": [(0, REST), (18, REST), (25, (-0.06, 0.18, -0.20)), (31, (-0.06, 0, -0.42), HIT), (56, (-0.06, 0, -0.42)), (64, (-0.06, 0.12, -0.14)), (72, REST), (78, REST)], "sole_hand_l": [(0, REST), (18, (-16, 0, 0)), (25, (-20, 0, 0)), (31, REST), (56, REST), (63, (-26, 0, 0)), (72, REST)],
    "sole_foot_l": [(0, REST), (24, REST), (34, (-24, 0, 0)), (54, (-16, 0, 0)), (70, REST)], "sole_foot_r": [(0, REST), (24, REST), (34, (-32, 0, 0)), (54, (-20, 0, 0)), (70, REST)], **both("ear", [(0, REST), (22, (34, 0, 0)), (50, (34, 0, 0)), (78, REST)]),
    "tail_root": [(0, REST), (22, (0, 0, 0)), (36, (30, 0, 0)), (78, REST)], "tail_tip": [(0, REST), (26, (0, 0, 0)), (42, (24, 0, 0)), (78, REST)],
})

# It sinks to the ground, looks, and is there.
OFF, LAND = 42, 64
COILED = (0, -0.31, 0.20)
AIR, OPEN, DOWN = ((0, 0.40, -0.10), (15, 0, 0)), ((0, 0.58, -0.18), (2, 0, 0)), ((0, 0.24, -0.22), (-14, 0, 0))
POUNCE = Keyed(114, blows=[LAND], main=[0, 14, 28, OFF, 48, 56, LAND, 72, 86, 114], keys={
    "body": [(0, REST), (18, (0, -0.27, 0.14)), (26, (0.03, -0.29, 0.18)), (33, (-0.03, -0.30, 0.19)), (OFF, COILED), (46, (0, -0.10, 0.02)), (50, AIR[0]), (56, OPEN[0]), (61, DOWN[0]), (LAND, (0, -0.10, -0.24), HIT), (70, (0, -0.28, -0.22)), (84, (0, -0.22, -0.14)), (114, REST)],
    "lean": [(0, REST), (18, (-3, 0, 0)), (OFF, (-2, 0, 0)), (46, (12, 0, 0)), (50, AIR[1]), (56, OPEN[1]), (61, DOWN[1]), (LAND, (-12, 0, 0), HIT), (70, (-5, 0, 0)), (114, REST)],
    "hips": [(0, REST), (18, (12, 0, 0)), (26, (13, 0, 6)), (33, (13, 0, -6)), (OFF, (15, 0, 0)), (48, (-13, 0, 0)), (55, (-15, 0, 0)), (LAND, (8, 0, 0)), (70, (16, 0, 0)), (114, REST)], "chest": [(0, REST), (18, (-6, 0, 0)), (OFF, (-7, 0, 0)), (48, (9, 0, 0)), (55, (8, 0, 0)), (LAND, (-8, 0, 0), HIT), (114, REST)],
    "head": [(0, REST), (18, (14, 0, 0)), (OFF, (16, 0, 0)), (48, (4, 0, 0)), (56, (14, 0, 0)), (LAND, (6, 0, 0), HIT), (74, (6, 14, 10)), (82, (8, -13, -9)), (92, (6, 0, 0)), (114, REST)], "jaw": [(0, REST), (OFF, (-20, 0, 0)), (53, (-54, 0, 0)), (60, (-54, 0, 0)), (LAND, (-10, 0, 0), HIT), (86, (-10, 0, 0)), (114, REST)],
    "hand_l": [(0, REST), (OFF - 2, REST), (45, (-0.03, 0.30, -0.18)), (51, lying("hand_l", *AIR, (0, 0.20, -0.34))), (57, lying("hand_l", *OPEN, (-0.06, 0.20, -0.46))), (LAND, (-0.08, 0, -0.64), HIT), (90, (-0.08, 0, -0.64)), (98, (-0.07, 0.13, -0.24)), (106, REST), (114, REST)], "sole_hand_l": [(0, REST), (OFF - 3, REST), (45, (-30, 0, 0)), (51, (16, 0, 0)), (57, (24, 0, 0)), (LAND, REST, HIT), (90, REST), (97, (-30, 0, 0)), (106, REST)],
    "hand_r": [(0, REST), (OFF - 2, REST), (45, (0.03, 0.34, -0.18)), (51, lying("hand_r", *AIR, (0, 0.20, -0.38))), (57, lying("hand_r", *OPEN, (0.06, 0.20, -0.50))), (LAND, (0.08, 0, -0.58), HIT), (84, (0.08, 0, -0.58)), (92, (0.07, 0.12, -0.40)), (100, REST), (114, REST)], "sole_hand_r": [(0, REST), (OFF - 3, REST), (45, (-30, 0, 0)), (51, (18, 0, 0)), (57, (26, 0, 0)), (LAND, REST, HIT), (84, REST), (91, (-30, 0, 0)), (100, REST)],
    "foot_l": [(0, REST), (46, REST), (52, lying("foot_l", *AIR, (0, 0.08, 0.36))), (57, lying("foot_l", *OPEN, (0, 0.20, 0.36))), (LAND, (-0.06, 0.28, 0.04)), (70, (-0.08, 0, -0.26), HIT), (92, (-0.08, 0, -0.26)), (100, (-0.06, 0.10, -0.18)), (108, REST), (114, REST)], "sole_foot_l": [(0, REST), (OFF - 2, REST), (46, (-46, 0, 0)), (53, (-68, 0, 0)), (LAND, (-38, 0, 0)), (70, REST), (92, REST), (99, (-26, 0, 0)), (108, REST)],
    "foot_r": [(0, REST), (46, REST), (52, lying("foot_r", *AIR, (0, 0.06, 0.38))), (57, lying("foot_r", *OPEN, (0, 0.18, 0.38))), (LAND + 1, (0.06, 0.28, 0.0)), (72, (0.08, 0, -0.32), HIT), (86, (0.08, 0, -0.32)), (94, (0.06, 0.10, -0.06)), (102, REST), (114, REST)], "sole_foot_r": [(0, REST), (OFF - 2, REST), (46, (-46, 0, 0)), (53, (-68, 0, 0)), (LAND + 1, (-38, 0, 0)), (72, REST), (86, REST), (93, (-26, 0, 0)), (102, REST)],
    **both("ear", [(0, REST), (18, (34, 0, 0)), (56, (42, 0, 0)), (LAND + 6, (14, 0, 0)), (114, REST)]), "tail_root": [(0, REST), (18, (-10, 14, 0)), (30, (-12, -14, 0)), (OFF, (-14, 0, 0)), (50, (-20, 0, 0)), (60, (12, 0, 0)), (72, (-28, 0, 0)), (114, REST)], "tail_tip": [(0, REST), (22, (-6, 22, 0)), (34, (-8, -24, 0)), (46, (0, 0, 0)), (58, (-20, 0, 0)), (70, (20, 0, 0)), (114, REST)],
})

# Onto something low.
CLIMB = Keyed(36, main=[0, 6, 12, 18, 24, 36], keys={
    "body": [(0, REST), (6, (0, 0.0, 0.03)), (14, (0, 0.12, -0.03)), (22, (0, 0.05, -0.05)), (36, REST)],
    "lean": [(0, REST), (6, (12, 0, 0)), (14, (12, 0, 0)), (22, (-6, 0, 0)), (36, REST)],
    "hand_l": [(0, REST), (6, (-0.03, 0.34, -0.20)), (12, (-0.03, 0.26, -0.18)), (22, REST), (36, REST)], "hand_r": [(0, REST), (7, (0.03, 0.32, -0.14)), (14, (0.03, 0.22, -0.10)), (24, REST), (36, REST)],
    "foot_l": [(0, REST), (8, REST), (16, (-0.04, 0.22, -0.06)), (26, REST), (36, REST)], "foot_r": [(0, REST), (10, REST), (18, (0.04, 0.22, -0.06)), (28, REST), (36, REST)],
    "sole_foot_l": [(0, REST), (8, (-30, 0, 0)), (16, (-20, 0, 0)), (26, REST)], "sole_foot_r": [(0, REST), (10, (-30, 0, 0)), (18, (-20, 0, 0)), (28, REST)],
})

MOVES = {
    "ready": READY, "walk": FEELING, "run": BLIND, "charge": CHARGE, "lash": LASH, "tear_loose": TEAR, "dazed": reeling(-2.0, -2.0), "defeat": falling_over(-3.0), "fall": dropping(-2.0), "climb": CLIMB,
    **titled({"ready": READY_BARE, "climb": bared(READY_BARE, CLIMB), "walk": bared(READY_BARE, PROWL), "run": bared(READY_BARE, HUNT), "dazed": bared(READY_BARE, reeling(-14.0, 4.0)), "defeat": bared(READY_BARE, falling_over(-34.0)), "fall": bared(READY_BARE, dropping(-16.0))}),
    "bite": bared(READY_BARE, BITE), "pounce": bared(READY_BARE, POUNCE),
}
