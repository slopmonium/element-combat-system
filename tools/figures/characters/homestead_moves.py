"""How the Homestead moves. Nothing hurries it: it shifts its weight before it lifts a paw, and what it carries
is always the last to stop. Its neck is quick, and slides in and out of the shell. See kit/moves/prowling.py
for what the parts mean. Lengths are real ones: its shell is one and a half metres above the ground."""
from kit.moves.pace import TROT, WALK, Pace
from kit.moves.poses import HIT, REST, Keyed
from kit.moves.prowling import both, swaying

PAWS = ("hand_l", "hand_r", "foot_l", "foot_r")


def shifting(last, middle, aside, up, rises, late=0.0, step=4):
    """The trunk goes from side to side once in a round, and up and down more often."""
    ways, heights = swaying(last, middle, (aside, 0, 0), 1, late, step), swaying(last, middle, (0, up, 0), rises, late, step)
    return [(frame, (way[0], height[1], middle[2])) for (frame, way), (_frame, height) in zip(ways, heights)]


# It stands and breathes so slowly that one could miss it.
ROUND = 300
READY = Keyed(ROUND, loop=True, keys={
    "body": swaying(ROUND, (0, -0.03, 0), (0.012, 0.014, 0), 2),
    "head": [(0, (0, 0, 0)), (70, (2, 9, 2)), (130, (0, 7, 2)), (200, (3, -10, -2)), (260, (1, -6, -1))],
    "nape": swaying(ROUND, (0, 0, 0), (0, 0, 0.035), 2, 0.1),
    "jaw": swaying(ROUND, (-2, 0, 0), (2, 0, 0), 2, 0.1),
    "tail_root": swaying(ROUND, (0, 0, 0), (0, 8, 0), 2, 0.1),
    "hand_l": [(0, (0, 0, -0.10))], "hand_r": [(0, (0, 0, 0.08))], "foot_l": [(0, (0, 0, 0.08))], "foot_r": [(0, (0, 0, -0.10))],
})


# The shell rolls from side to side over short, thick legs, and the head goes ahead of each step.
STEPS = 78
WALKING = Pace(stride=1.5, last=STEPS, lands=WALK, stance=0.64, lift=(0.17, 0.14), push=22, kick=8, toes=5).keyed({
    "body": shifting(STEPS, (0, -0.13, 0), 0.070, 0.022, 2, 0.05, 3),
    "lean": swaying(STEPS, (-1, 0, 0), (0.6, 1.5, 3.2), 1, 0.05, 3),
    "head": swaying(STEPS, (1, 0, 0), (2.5, 0, 0), 2, 0.2, 3), "nape": swaying(STEPS, (0, 0, -0.03), (0, 0, 0.07), 2, 0.1, 3),
    "jaw": swaying(STEPS, (-3, 0, 0), (2, 0, 0), 2, 0.3, 3), "tail_root": swaying(STEPS, (0, 0, 0), (0, 14, 0), 1, 0.35, 3),
})


# In anger it trots, which looks like a house that comes down a hill.
TROTS = 46
RUNNING = Pace(stride=2.3, last=TROTS, lands=TROT, stance=0.44, lift=(0.24, 0.20), push=26, kick=10, toes=6).keyed({
    "body": shifting(TROTS, (0, -0.16, 0), 0.030, 0.055, 2, 0.10, 2),
    "lean": swaying(TROTS, (-2, 0, 0), (1.8, 0, 2.4), 1, 0.05, 2),
    "head": swaying(TROTS, (-3, 0, 0), (4, 0, 0), 2, 0.3, 2), "nape": swaying(TROTS, (0, 0, -0.12), (0, 0, 0.05), 2, 0.2, 2),
    "jaw": swaying(TROTS, (-10, 0, 0), (4, 0, 0), 2, 0.4, 2), "tail_root": swaying(TROTS, (-12, 0, 0), (4, 8, 0), 1, 0.35, 2),
})


# The neck goes far back into the shell and shoots out of it.
SNAPPED = 45
SNAP = Keyed(90, blows=[SNAPPED], main=[0, 20, 36, 41, SNAPPED, 52, 66, 90], keys={
    "body": [(0, REST), (22, (0, -0.10, 0.16)), (37, (0, -0.13, 0.20)), (SNAPPED, (0, -0.10, -0.20), HIT), (56, (0, -0.11, -0.16)), (90, REST)],
    "lean": [(0, REST), (30, (3, 0, 0)), (SNAPPED, (-3, 0, 0), HIT), (58, (-2, 0, 0)), (90, REST)],
    "nape": [(0, REST), (20, (0, 0, 0.42)), (37, (0, 0.02, 0.56)), (SNAPPED, (0, 0, -0.42), HIT), (52, (0, 0, -0.36)), (70, (0, 0, 0.05)), (90, REST)],
    "head": [(0, REST), (22, (8, 6, 4)), (37, (13, 5, 8)), (SNAPPED, (-3, 0, 0), HIT), (52, (-6, -7, -10)), (60, (-2, 6, 8)), (70, (2, -2, -2)), (90, REST)],
    "jaw": [(0, REST), (24, (-6, 0, 0)), (36, (-26, 0, 0)), (41, (-34, 0, 0)), (SNAPPED, (3, 0, 0), HIT), (60, (2, 0, 0)), (74, (-8, 0, 0)), (90, REST)],
    "tail_root": [(0, REST), (34, (-10, 0, 0)), (50, (14, 0, 0)), (90, REST)],
})


# It lifts its whole front off the ground, hangs there for a moment and lets it fall.
STOMPED = 81
STOMP = Keyed(144, blows=[STOMPED], main=[0, 18, 40, 58, 70, 76, STOMPED, 92, 116, 144], keys={
    "body": [(0, REST), (20, (0, -0.20, 0.10)), (46, (0, 0.18, 0.26)), (66, (0, 0.22, 0.28)), (75, (0, 0.10, 0.10)), (STOMPED, (0, -0.26, -0.08), HIT), (90, (0, -0.20, -0.07)), (98, (0, -0.24, -0.06)), (144, REST)],
    "lean": [(0, REST), (20, (-6, 0, 0)), (46, (24, 0, 2)), (66, (28, 0, -1)), (75, (14, 0, 0)), (STOMPED, (-4, 0, 0), HIT), (90, (1, 0, 0)), (100, (-1, 0, 0)), (144, REST)],
    "nape": [(0, REST), (20, (0, 0, 0.10)), (54, (0, 0, -0.10)), (STOMPED, (0, 0, 0.26), HIT), (96, (0, 0, 0.16)), (144, REST)],
    "head": [(0, REST), (20, (-6, 0, 0)), (46, (-6, 0, 0)), (66, (-12, 0, 0)), (STOMPED, (12, 0, 0), HIT), (92, (-4, 0, 0)), (110, (2, 0, 0)), (144, REST)],
    "jaw": [(0, REST), (40, (-8, 0, 0)), (62, (-22, 0, 0)), (STOMPED, (0, 0, 0)), (100, (-10, 0, 0)), (144, REST)],
    "hand_r": [(0, REST), (20, REST), (34, (0.02, 0.55, 0.02)), (48, (0.06, 1.12, 0.02)), (66, (0.08, 1.28, -0.02)), (75, (0.08, 0.80, -0.12)), (STOMPED, (0.10, 0, -0.12), HIT), (112, (0.10, 0, -0.12)), (122, (0.05, 0.10, -0.06)), (132, REST), (144, REST)],
    "hand_l": [(0, REST), (18, REST), (32, (-0.02, 0.55, 0.02)), (48, (-0.06, 1.06, 0.02)), (66, (-0.08, 1.22, -0.02)), (75, (-0.08, 0.76, -0.12)), (STOMPED, (-0.10, 0, -0.12), HIT), (120, (-0.10, 0, -0.12)), (130, (-0.05, 0.10, -0.06)), (140, REST), (144, REST)],
    **both("sole_hand", [(0, REST), (20, REST), (34, (-22, 0, 0)), (66, (12, 0, 0)), (76, (8, 0, 0)), (STOMPED, REST, HIT), (112, REST), (122, (-14, 0, 0)), (132, REST)]),
    "tail_root": [(0, REST), (46, (-30, 0, 0)), (66, (-36, 0, 0)), (84, (10, 0, 0)), (110, REST)],
})


# It braces itself, and three times a jolt goes up through the shell and throws a shard off its back.
THROWS = [54, 69, 84]


def _jolted(first, down, up):
    """Down before each throw and up with it."""
    return [key for throw in THROWS for key in ((throw - 7, down), (throw, up, HIT))][first:]


SHARDS = Keyed(138, blows=THROWS, main=[0, 24, *[frame for throw in THROWS for frame in (throw - 7, throw)], 96, 138], keys={
    "body": [(0, REST), (26, (0, -0.24, 0.04)), *_jolted(0, (0, -0.30, 0.05), (0, -0.06, 0.02)), (96, (0, -0.16, 0.02)), (138, REST)],
    "lean": [(0, REST), (26, (-3, 0, 0)), (47, (-4, 0, 0)), (54, (3, 0, 3), HIT), (62, (-3, 0, 0)), (69, (3, 0, -3), HIT), (77, (-3, 0, 0)), (84, (5, 0, 0), HIT), (98, (0, 0, 0)), (138, REST)],
    "nape": [(0, REST), (26, (0, 0, 0.36)), (84, (0, 0, 0.40)), (104, (0, 0, 0.10)), (138, REST)],
    "head": [(0, REST), (26, (-8, 0, 0)), *_jolted(0, (-10, 0, 0), (-2, 0, 0)), (100, (6, 0, 0)), (138, REST)],
    "jaw": [(0, REST), (30, (2, 0, 0)), (84, (2, 0, 0)), (100, (-16, 0, 0)), (138, REST)],
    **both("hand", [(0, REST), (10, REST), (18, (0.06, 0.12, -0.04)), (26, (0.12, 0, -0.08), HIT), (108, (0.12, 0, -0.08)), (118, (0.06, 0.12, -0.04)), (128, REST), (138, REST)]),
    "tail_root": [(0, REST), *_jolted(0, (-10, 0, 0), (10, 0, 0)), (138, REST)],
})


# It drops onto the ground with everything drawn in. Then the shell begins to shake, harder and
# harder, jumps off the ground and comes down on its feet.
SHUT, BURST, SHOOK = 24, 252, 138
DEEP = -0.72


def _shaking():
    """How the shell trembles before it bursts open."""
    frames = range(SHOOK, BURST - 18, 4)
    return [(frame, (0, 0, (1 if index % 2 else -1) * (0.5 + 2.4 * index / len(frames)))) for index, frame in enumerate(frames)]


def _tucked(aside, along):
    """A paw that is drawn in under the shell, and lands where it stood."""
    return [(0, REST), (8, REST), (16, (aside * 0.6, 0.10, along * 0.6)), (SHUT + 2, (aside, 0, along)), (BURST - 18, (aside, 0, along)), (BURST - 9, (aside * 0.2, 0.34, along * 0.2)), (BURST, REST, HIT), (300, REST)]


WITHDRAW = Keyed(300, blows=[SHUT, BURST], main=[0, 8, 16, SHUT, 40, SHOOK, 170, 200, BURST - 18, BURST - 9, BURST, 262, 280, 300], keys={
    "body": [(0, REST), (8, (0, 0.03, 0)), (SHUT, (0, DEEP, 0), HIT), (30, (0, DEEP + 0.04, 0)), (36, (0, DEEP, 0)), (BURST - 18, (0, DEEP, 0)), (BURST - 9, (0, 0.30, 0)), (BURST, (0, -0.24, 0), HIT), (264, (0, -0.10, 0)), (276, (0, -0.16, 0)), (300, REST)],
    "lean": [(0, REST), (SHUT, (0, 0, 0)), (30, (1.5, 0, 0)), (38, (0, 0, 0)), *_shaking(), (BURST - 18, (0, 0, 0)), (BURST - 9, (3, 0, 0)), (BURST, (-2, 0, 0), HIT), (264, (1, 0, 0)), (300, REST)],
    "nape": [(0, REST), (8, (0, 0, 0.10)), (20, (0, -0.24, 1.46)), (BURST - 18, (0, -0.24, 1.46)), (BURST - 6, (0, 0, 0.50)), (BURST + 4, (0, 0, -0.16)), (276, (0, 0, 0.05)), (300, REST)],
    "head": [(0, REST), (8, (4, 0, 0)), (20, (0, 0, 0)), (BURST - 14, (0, 0, 0)), (BURST + 4, (14, 0, 0)), (274, (6, 0, 0)), (300, REST)],
    "jaw": [(0, REST), (10, (-10, 0, 0)), (20, (2, 0, 0)), (BURST - 10, (2, 0, 0)), (BURST + 4, (-34, 0, 0)), (272, (-28, 0, 0)), (300, REST)],
    "hand_r": _tucked(-0.34, 0.24), "hand_l": _tucked(0.34, 0.24), "foot_r": _tucked(-0.30, -0.22), "foot_l": _tucked(0.30, -0.22),
    "tail_root": [(0, REST), (20, (-24, 0, 0)), (BURST - 18, (-24, 0, 0)), (BURST, (14, 0, 0)), (300, REST)],
})


# It draws its head in, stretches its neck as far as it goes, and bellows at the sky.
CALLED = 102
BELLOW = Keyed(156, blows=[CALLED], main=[0, 24, 44, 56, 80, CALLED, 124, 156], keys={
    "body": [(0, REST), (26, (0, -0.24, 0.14)), (52, (0, -0.07, -0.06)), (CALLED, (0, -0.06, -0.08)), (124, (0, -0.06, -0.04)), (156, REST)],
    "lean": [(0, REST), (26, (-4, 0, 0)), (52, (6, 0, 0)), (74, (7, 0, 1.5)), (90, (7, 0, -1.5)), (CALLED, (7, 0, 0)), (128, (2, 0, 0)), (156, REST)],
    "nape": [(0, REST), (26, (0, 0, 0.46)), (52, (0, 0.02, -0.36)), (CALLED, (0, 0.02, -0.38)), (126, (0, 0, 0.02)), (156, REST)],
    "head": [(0, REST), (26, (-10, 0, 0)), (52, (28, 0, 0)), (66, (26, 8, 3)), (82, (30, -8, -3)), (CALLED, (28, 0, 0)), (126, (2, 0, 0)), (156, REST)],
    "jaw": [(0, REST), (28, (0, 0, 0)), (50, (-34, 0, 0)), (62, (-29, 0, 0)), (74, (-36, 0, 0)), (86, (-29, 0, 0)), (CALLED, (-34, 0, 0)), (122, (-6, 0, 0)), (156, REST)],
    "tail_root": [(0, REST), (28, (-14, 0, 0)), (56, (-22, 0, 0)), (CALLED, (-22, 0, 0)), (156, REST)],
})


# Knocked out of its calm: the shell drags it from one side to the other, and the head hangs far out.
DAZE = 144
DAZED = Keyed(DAZE, loop=True, main=list(range(0, DAZE + 1, 12)), keys={
    "body": swaying(DAZE, (0, -0.30, 0), (0.10, 0, 0.03), 1),
    "lean": swaying(DAZE, (-4, 0, 0), (1.5, 0, -5), 1, 0.04),
    "nape": swaying(DAZE, (0, 0, -0.26), (0, 0, 0.05), 1, 0.1),
    "head": swaying(DAZE, (-10, 0, 0), (4, 14, -10), 1, 0.24), "jaw": swaying(DAZE, (-15, 0, 0), (4, 5, 0), 1, 0.30),
    **both("hand", [(0, (0.14, 0, -0.10))]), **both("foot", [(0, (0.12, 0, 0.06))]),
    "tail_root": swaying(DAZE, (0, 0, 0), (0, 10, 0), 1, 0.25),
})


# Its legs give way, the shell comes down for good, and the neck sinks out of it onto the ground.
DEFEAT = Keyed(108, main=[0, 14, 30, 42, 52, 70, 90, 108], keys={
    "body": [(0, REST), (14, (0.04, -0.06, 0.08)), (28, (-0.05, -0.26, 0.02)), (42, (0, -0.70, -0.02), HIT), (48, (0, -0.65, -0.02)), (54, (0, -0.70, -0.02)), (108, (0, -0.70, -0.02))],
    "lean": [(0, REST), (14, (4, 0, -3)), (28, (-3, 0, 6)), (42, (1, 0, 3), HIT), (48, (-1, 0, 2)), (54, (0, 0, 2.5)), (108, (0, 0, 2.5))],
    "nape": [(0, REST), (14, (0, 0, 0.12)), (36, (0, 0, -0.10)), (62, (0, 0.02, -0.30)), (108, (0, 0.02, -0.32))],
    "head": [(0, REST), (14, (24, 6, 0)), (30, (18, 0, -4)), (46, (12, 0, 0)), (70, (-5, 3, 5), HIT), (78, (-3, 3, 5)), (86, (-5, 3, 5)), (108, (-5, 3, 5))],
    "jaw": [(0, REST), (14, (-34, 0, 0)), (36, (-16, 0, 0)), (70, (-3, 0, 0)), (108, (-4, 0, 0))],
    **both("hand", [(0, REST), (26, REST), (36, (0.12, 0.05, -0.08)), (44, (0.26, 0, -0.16)), (108, (0.26, 0, -0.16))]),
    **both("foot", [(0, REST), (28, REST), (38, (0.12, 0.05, 0.08)), (46, (0.26, 0, 0.14)), (108, (0.26, 0, 0.14))]),
    "tail_root": [(0, REST), (16, (-10, 0, 0)), (42, (-34, 0, 0)), (108, (-30, 0, 0))],
})


# In the air the legs look for the ground.
DROP = 48
FALL = Keyed(DROP, loop=True, main=list(range(0, DROP + 1, 6)), keys={
    "body": [(0, (0, 0.16, 0))], "lean": swaying(DROP, (-4, 0, 0), (1.5, 0, 2), 1), "nape": [(0, (0, 0, 0.20))],
    "head": swaying(DROP, (6, 0, 0), (2, 0, 0), 1, 0.2), "jaw": [(0, (-18, 0, 0))],
    **{paw: swaying(DROP, place, (0, 0.05, 0.07), 1, late) for paw, place, late in (("hand_l", (-0.05, 0.12, -0.12), 0.0), ("hand_r", (0.05, 0.12, -0.12), 0.5), ("foot_l", (-0.05, 0.10, 0.12), 0.3), ("foot_r", (0.05, 0.10, 0.12), 0.8))},
    **{f"sole_{paw}": [(0, (-18, 0, 0))] for paw in PAWS},
    "tail_root": swaying(DROP, (20, 0, 0), (0, 6, 0), 1),
})


# Over an edge: one side after the other, and the shell comes last.
CLIMB = Keyed(48, main=[0, 8, 16, 24, 32, 48], keys={
    "body": [(0, REST), (8, (0, 0.02, 0.05)), (18, (0, 0.12, -0.04)), (30, (0, 0.02, -0.06)), (48, REST)],
    "lean": [(0, REST), (8, (15, 0, 0)), (18, (10, 0, 0)), (30, (-6, 0, 0)), (48, REST)],
    "nape": [(0, REST), (12, (0, 0, -0.20)), (30, (0, 0, 0.10)), (48, REST)], "head": [(0, REST), (8, (-6, 0, 0)), (28, (6, 0, 0)), (48, REST)],
    "hand_l": [(0, REST), (8, (-0.03, 0.55, -0.22)), (16, (-0.03, 0.44, -0.18)), (28, REST), (48, REST)], "hand_r": [(0, REST), (9, (0.03, 0.50, -0.20)), (18, (0.03, 0.36, -0.14)), (30, REST), (48, REST)],
    "foot_l": [(0, REST), (12, REST), (22, (-0.04, 0.26, -0.10)), (34, REST), (48, REST)], "foot_r": [(0, REST), (15, REST), (25, (0.04, 0.26, -0.08)), (37, REST), (48, REST)],
    "sole_foot_l": [(0, REST), (12, (-22, 0, 0)), (22, (-16, 0, 0)), (34, REST)], "sole_foot_r": [(0, REST), (15, (-22, 0, 0)), (25, (-16, 0, 0)), (37, REST)],
    "tail_root": [(0, REST), (12, (16, 0, 0)), (28, (14, 0, 0)), (48, REST)],
})

# In peace it stretches its neck down to the grass, tears off a mouthful, moves on a little and
# chews with its head up.
GRAZED = 330


def _chewing(first, last, wide):
    """The jaw goes round and round."""
    return [(frame, (-(wide if index % 2 else 2), (3 if index % 4 < 2 else -3), 0)) for index, frame in enumerate(range(first, last, 13))]


GRAZE = Keyed(GRAZED, main=[0, 40, 60, 72, 100, 126, 138, 166, 192, 204, 240, GRAZED], keys={
    "body": [(0, REST), (44, (0, -0.16, -0.06)), (64, (0, -0.17, -0.07)), (72, (0, -0.15, -0.03), HIT), (126, (0.02, -0.17, -0.07)), (138, (0.02, -0.15, -0.03), HIT), (192, (-0.02, -0.17, -0.07)), (204, (-0.02, -0.15, -0.03), HIT), (250, (0, -0.02, 0)), (GRAZED, REST)],
    "lean": [(0, REST), (44, (-5, 0, 0)), (204, (-5, 0, 0)), (250, REST), (GRAZED, REST)],
    "nape": [(0, REST), (44, (0, -0.02, -0.34)), (64, (0, -0.03, -0.36)), (72, (0, 0.02, -0.26), HIT), (112, (0, 0.01, -0.30)), (126, (0, -0.03, -0.36)), (138, (0, 0.02, -0.26), HIT), (178, (0, 0.01, -0.30)), (192, (0, -0.03, -0.36)), (204, (0, 0.02, -0.26), HIT), (250, (0, 0, -0.04)), (GRAZED, REST)],
    "head": [(0, REST), (44, (-40, 4, 0)), (64, (-41, 5, 3)), (72, (-34, 6, 8), HIT), (112, (-38, -8, 0)), (126, (-41, -9, -3)), (138, (-34, -10, -8), HIT), (178, (-38, 10, 0)), (192, (-41, 11, 3)), (204, (-34, 12, 8), HIT), (250, (4, 6, 0)), (300, (2, -4, 0)), (GRAZED, REST)],
    "jaw": [(0, REST), (52, (-20, 0, 0)), (64, (-22, 0, 0)), (70, (0, 0, 0)), *_chewing(80, 106, 9), (118, (-22, 0, 0)), (136, (0, 0, 0)), *_chewing(146, 172, 9), (184, (-22, 0, 0)), (202, (0, 0, 0)), *_chewing(222, 312, 10), (GRAZED, REST)],
    "tail_root": [(0, REST), (90, (0, 10, 0)), (180, (0, -10, 0)), (270, (0, 8, 0)), (GRAZED, REST)],
})

MOVES = {"ready": READY, "walk": WALKING, "run": RUNNING, "snap": SNAP, "stomp": STOMP, "shards": SHARDS, "withdraw": WITHDRAW, "bellow": BELLOW, "dazed": DAZED, "defeat": DEFEAT, "fall": FALL, "climb": CLIMB, "graze": GRAZE}
