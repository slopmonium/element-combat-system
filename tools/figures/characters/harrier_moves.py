"""How the Harrier moves. It never lands: it hangs in the air on deep beats of its wings, and is gone when it folds
them. Only what goes wrong brings it down. See bird_moves.py for what the parts mean. The middle of its body is almost
a metre and a half above the ground."""
from characters.bird_moves import beating, bending, bobbing, flown
from characters.harrier import BODY, HIGH
from kit.moves.poses import HIT, REST, Keyed
from kit.moves.prowling import both, swaying

HANGING = (0, 0.02, -0.01, -10) ## its talons at ease
TUCKED = (-0.02, 0.185, 0.150, -78) ## drawn up under its tail
REACHING = (0.02, 0.120, -0.165, 62) ## held out ahead
FOLDED = (14, 34, -20, 62, -6, 0) ## its wings in a fall: elbows out, tips swept back
WIDE = (22, -14, -12, -12, 6, 24) ## its wings as a brake, the undersides ahead
FLOOR = -HIGH + 0.185 ## how far down its body lies on its belly


def move(last, flight, loop=False, keys=None, main=None, **others):
    """[flight] is what bird_moves.py works out, [keys] is what else it does, as in prowling.py. What an action leaves out
    stays the way it is while it hovers."""
    others["main"] = main or list(range(0, last + (0 if loop else 1), 4))
    return Keyed(last, loop=loop, keys=flown(BODY, last, flight, loop) | ({} if loop else AT_FIRST) | (keys or {}), **others)


# Hovering, upright, on two beats of its wings. Its head stays in its place while the body bobs.
BEAT = 44
ROUND = BEAT * 2
LEANS = swaying(ROUND, (27, 0, 0), (3, 0, 0), 2, 0.1)
HOVERS = {
    "head": swaying(ROUND, (-27, 0, 0), (-3, 4, 0), 2, 0.1), "tail_root": swaying(ROUND, (-16, 0, 0), (7, 0, 0), 2, 0.25),
    "tail_tip": swaying(ROUND, (-5, 0, 0), (6, 0, 0), 2, 0.38), "vane": swaying(ROUND, (0, -4, 0), (0, 5, 0), 2, 0.2),
}
READY = move(ROUND, {
    "body": bobbing(0, BEAT, rounds=2), "lean": LEANS, "wing": beating(0, BEAT, rounds=2), "tips": bending(0, BEAT, rounds=2),
    "talons": [(0, HANGING), (BEAT, (0, 0.03, 0.0, -16))],
}, True, keys={part: keys for part, keys in HOVERS.items() if part != "vane"} | both("vane", HOVERS["vane"]))
## How it hangs in the first picture, where every other move begins and ends.
LEAN = LEANS[0][1]
HEAD, TAIL, TIP, VANE = (HOVERS[part][0][1] for part in ("head", "tail_root", "tail_tip", "vane"))
AT_FIRST = {part: [(0, value)] for part, value in {"head": HEAD, "tail_root": TAIL, "tail_tip": TIP}.items()} | both("vane", [(0, VANE)])
VANE_L = AT_FIRST["vane_l"][0][1]

GLIDE = 44
WALKING = move(GLIDE, {
    "body": bobbing(0, GLIDE, high=0.03), "lean": swaying(GLIDE, (13, 0, 0), (2.5, 0, 0), 1, 0.1),
    "wing": beating(0, GLIDE, 42, -24), "tips": bending(0, GLIDE), "talons": [(0, (0, 0.08, 0.05, -34)), (GLIDE // 2, (0, 0.09, 0.05, -40))],
}, True, stride=2.4, keys={
    "head": swaying(GLIDE, (-13, 0, 0), (-2.5, 0, 0), 1, 0.1), "tail_root": swaying(GLIDE, (-8, 0, 0), (6, 0, 0), 1, 0.25), "tail_tip": swaying(GLIDE, (-3, 0, 0), (6, 0, 0), 1, 0.38),
})

SPEEDING = 34
RUNNING = move(SPEEDING, {
    "body": bobbing(0, SPEEDING, (0, -0.10, 0), 0.05), "lean": swaying(SPEEDING, (-7, 0, 0), (2, 0, 0), 1, 0.1),
    "wing": beating(0, SPEEDING, 52, -34, sweep=8), "tips": bending(0, SPEEDING, size=1.2), "talons": [(0, TUCKED)], "toes": [(0, (-24,))],
}, True, stride=4.2, keys={
    "head": swaying(SPEEDING, (7, 0, 0), (-2, 0, 0), 1, 0.1), "tail_root": swaying(SPEEDING, (0, 0, 0), (5, 0, 0), 1, 0.25), "tail_tip": swaying(SPEEDING, (0, 0, 0), (6, 0, 0), 1, 0.38), **both("vane", [(0, (0, 8, 0))]),
})


# The dive. It climbs above its prey, folds its wings, and falls along the line it has chosen. At the end it is a hand's
# breadth above the ground: whoever was struck let it get away with that, and it swings up again.
FALLS, ENDS = 57, 94
DIVE = move(150, {
    "body": [(0, (0, 0, 0)), (10, (0, -0.10, 0.06)), (36, (0, 0.92, 0.42)), (50, (0, 1.05, 0.46)), (FALLS, (0, 0.92, 0.34)), (72, (0, -0.42, 0)), (82, (0, -0.72, 0)), (ENDS, (0, -0.86, -0.10)), (108, (0, -0.55, -0.42)), (128, (0, 0.10, -0.16)), (150, (0, 0, 0))],
    "lean": [(0, LEAN), (10, (16, 0, 0)), (28, (40, 0, 0)), (46, (22, 0, 0)), (FALLS, (-38, 0, 0)), (68, (-40, 0, 0)), (82, (-9, 0, 0)), (ENDS, (4, 0, 0)), (106, (48, 0, 0)), (124, (44, 0, 0)), (150, LEAN)],
    "wing": [(0, (50, 8, 0, 12, -8, 0)), (8, (58, 6, 0, 8, -4, 0)), (18, (-34, -14, -10, 0, 6, -10)), (28, (40, 10, -6, 30, -18, 8)), (36, (62, -6, -6, -4, 4, 6)), (47, (56, -4, -6, 0, 4, 4)), (FALLS, FOLDED), (78, FOLDED), (88, (18, 24, -14, 46, 0, 0)), (ENDS, (26, 4, -10, 14, 8, 10)), (104, WIDE), (114, (-30, -14, -10, 2, 6, -6)), (126, (46, 10, -4, 24, -12, 6)), (138, (-24, -10, -8, 4, 6, -6)), (150, (50, 8, 0, 12, -8, 0))],
    "tips": [(0, (-4,)), (13, (16,)), (26, (-14,)), (36, (0,)), (FALLS, (0,)), (ENDS, (6,)), (109, (16,)), (120, (-14,)), (132, (14,)), (150, (-4,))],
    "talons": [(0, HANGING), (30, (0, 0.05, 0, -20)), (50, TUCKED), (70, TUCKED), (84, REACHING), (ENDS, REACHING), (112, (0, 0.08, -0.06, 20)), (150, HANGING)],
    "toes": [(0, (0,)), (50, (-24,)), (70, (-20,)), (82, (26,)), (ENDS, (-30,)), (120, (-24,)), (150, (0,))],
}, blows=[FALLS, ENDS], main=[0, 8, 18, 28, 36, 47, FALLS, 68, 82, ENDS, 104, 114, 126, 138, 150], keys={
    "head": [(0, HEAD), (10, (-10, 0, 0)), (28, (-46, 0, 0)), (46, (-52, 0, 0)), (FALLS, (22, 0, 0)), (70, (28, 0, 0)), (84, (6, 0, 0)), (ENDS, (-4, 0, 0)), (108, (-44, 0, 0)), (150, HEAD)],
    "jaw": [(0, REST), (18, (-4, 0, 0)), (26, (-34, 0, 0)), (44, (-30, 0, 0)), (54, (-4, 0, 0)), (72, (-4, 0, 0)), (82, (-26, 0, 0)), (100, (-10, 0, 0)), (130, REST)],
    "tail_root": [(0, TAIL), (20, (-30, 0, 0)), (40, (6, 0, 0)), (FALLS, (10, 0, 0)), (74, (12, 0, 0)), (ENDS, (-16, 0, 0)), (108, (-44, 0, 0)), (150, TAIL)], "tail_tip": [(0, TIP), (FALLS, (6, 0, 0)), (78, (14, 0, 0)), (106, (-22, 0, 0)), (150, TIP)],
    **both("vane", [(0, VANE), (44, (0, -10, 0)), (FALLS, (0, 13, 0)), (82, (0, 10, 0)), (104, (0, -16, 0)), (150, VANE)]),
})


# It throws itself back and strikes with both feet at once.
GRABS = 39
CLUTCH = move(78, {
    "body": [(0, (0, 0, 0)), (14, (0, 0.10, 0.16)), (28, (0, 0.24, 0.22)), (GRABS, (0, -0.12, -0.52), HIT), (50, (0, -0.14, -0.44)), (78, (0, 0, 0))],
    "lean": [(0, LEAN), (14, (18, 0, 0)), (28, (34, 0, 0)), (GRABS, (58, 0, 0), HIT), (52, (52, 0, 0)), (78, LEAN)],
    "wing": [(0, (50, 8, 0, 12, -8, 0)), (10, (-20, -10, -8, 4, 6, -8)), (20, (30, 14, -6, 34, -18, 8)), (29, (64, 4, -4, 4, 4, 8)), (GRABS, (34, -20, -14, -16, 8, 26), HIT), (54, (-26, -12, -8, 0, 6, -8)), (66, (12, 16, -6, 38, -20, 10)), (78, (50, 8, 0, 12, -8, 0))],
    "tips": [(0, (-4,)), (15, (14,)), (24, (-12,)), (GRABS, (12,)), (60, (-14,)), (78, (-4,))],
    "talons": [(0, HANGING), (28, (0, 0.13, 0.05, 6)), (GRABS, (0.03, 0.15, -0.20, 66), HIT), (54, (0, 0.12, -0.12, 40)), (78, HANGING)],
    "toes": [(0, (0,)), (28, (30,)), (GRABS - 3, (34,)), (GRABS + 3, (-34,)), (56, (-28,)), (78, (0,))],
}, blows=[GRABS], main=[0, 10, 20, 29, GRABS, 54, 66, 78], keys={
    "head": [(0, HEAD), (14, (-18, 0, 0)), (28, (-32, 0, 0)), (GRABS, (-48, 0, 0)), (78, HEAD)], "jaw": [(0, REST), (22, (-6, 0, 0)), (32, (-32, 0, 0)), (50, (-24, 0, 0)), (70, REST)],
    "tail_root": [(0, TAIL), (28, (-28, 0, 0)), (GRABS, (-48, 0, 0)), (54, (-40, 0, 0)), (78, TAIL)], **both("vane", [(0, VANE), (GRABS, (0, -16, 0)), (78, VANE)]),
})


# Both wings go far up and back, and then throw all the air they hold ahead of it, twice.
GUSTS = 60
GUST = move(120, {
    "body": [(0, (0, 0, 0)), (20, (0, 0.06, 0.04)), (46, (0, 0.30, 0.10)), (GUSTS, (0, 0.22, 0.20)), (74, (0, 0.24, 0.20)), (88, (0, 0.20, 0.28)), (120, (0, 0, 0))],
    "lean": [(0, LEAN), (24, (30, 0, 0)), (46, (44, 0, 0)), (GUSTS, (58, 0, 0)), (74, (50, 0, 0)), (88, (58, 0, 0)), (120, LEAN)],
    "wing": [(0, (50, 8, 0, 12, -8, 0)), (12, (-20, -10, -8, 4, 6, -8)), (26, (34, 18, -4, 30, -14, 8)), (46, (56, 30, 6, 14, 10, 12)), (54, (30, 0, -10, 4, 0, 0)), (GUSTS + 4, (-8, -50, -44, -44, -16, -10)), (76, (46, 22, 2, 18, 2, 10)), (90, (-6, -48, -42, -42, -16, -10)), (106, (14, 14, -6, 38, -20, 10)), (120, (50, 8, 0, 12, -8, 0))],
    "tips": [(0, (-4,)), (18, (12,)), (32, (-12,)), (46, (6,)), (56, (18,)), (70, (-10,)), (83, (18,)), (98, (-14,)), (120, (-4,))],
    "talons": [(0, HANGING), (46, (0, 0.10, -0.03, 14)), (GUSTS, (0, 0.10, -0.06, 26)), (94, (0, 0.10, -0.06, 24)), (120, HANGING)],
}, blows=[GUSTS], main=[0, 12, 26, 46, 54, GUSTS + 4, 76, 90, 106, 120], keys={
    "head": [(0, HEAD), (46, (-42, 0, 0)), (GUSTS, (-52, 0, 0)), (90, (-54, 0, 0)), (120, HEAD)], "jaw": [(0, REST), (50, (-6, 0, 0)), (60, (-30, 0, 0)), (92, (-26, 0, 0)), (112, REST)],
    "tail_root": [(0, TAIL), (46, (-24, 0, 0)), (GUSTS + 4, (-46, 0, 0)), (76, (-26, 0, 0)), (92, (-46, 0, 0)), (120, TAIL)], **both("vane", [(0, VANE), (50, (0, -16, 0)), (94, (0, -16, 0)), (120, VANE)]),
})


# Two hard beats throw it backwards and up, away from whoever presses it.
SOAR = move(60, {
    "body": [(0, (0, 0, 0)), (7, (0, -0.16, 0.02)), (22, (0, 0.50, 0.08)), (38, (0, 0.44, 0.02)), (60, (0, 0, 0))],
    "lean": [(0, LEAN), (8, (20, 0, 0)), (20, (66, 0, 0)), (36, (50, 0, 0)), (60, LEAN)],
    "wing": [(0, (50, 8, 0, 12, -8, 0)), (7, (66, 10, 0, 8, 2, 6)), (18, (-20, -40, -34, -32, -10, -8)), (28, (40, 16, -4, 32, -16, 8)), (38, (-22, -24, -20, -16, -4, -8)), (49, (14, 16, -6, 38, -20, 10)), (60, (50, 8, 0, 12, -8, 0))],
    "tips": [(0, (-4,)), (12, (18,)), (24, (-14,)), (33, (16,)), (46, (-14,)), (60, (-4,))],
    "talons": [(0, HANGING), (16, REACHING), (36, (0, 0.08, -0.04, 16)), (60, HANGING)],
}, main=[0, 7, 18, 28, 38, 49, 60], keys={
    "head": [(0, HEAD), (20, (-58, 0, 0)), (36, (-46, 0, 0)), (60, HEAD)], "jaw": [(0, REST), (8, (-28, 0, 0)), (24, (-22, 0, 0)), (40, REST)],
    "tail_root": [(0, TAIL), (18, (-46, 0, 0)), (60, TAIL)], **both("vane", [(0, VANE), (18, (0, -16, 0)), (60, VANE)]),
})


# It rises with its wings spread wide and screams for its side.
CALLS = 78
SCREECH = move(126, {
    "body": [(0, (0, 0, 0)), (16, (0, -0.08, 0)), (44, (0, 0.34, 0.06)), (CALLS, (0, 0.40, 0.04)), (100, (0, 0.36, 0.04)), (126, (0, 0, 0))],
    "lean": [(0, LEAN), (30, (40, 0, 0)), (66, (46, 0, 0)), (CALLS, (30, 0, 0)), (98, (34, 0, 0)), (126, LEAN)],
    "wing": [(0, (50, 8, 0, 12, -8, 0)), (12, (-26, -12, -10, 4, 6, -8)), (22, (24, 16, -6, 36, -20, 10)), (32, (54, 6, 0, 8, -4, 4)), (42, (-26, -12, -10, 4, 6, -8)), (52, (24, 16, -6, 36, -20, 10)), (66, (62, 20, 0, 10, 4, 10)), (CALLS, (20, -16, -14, -14, 10, 14)), (98, (26, -12, -12, -10, 8, 12)), (112, (-24, -12, -10, 4, 6, -8)), (126, (50, 8, 0, 12, -8, 0))],
    "tips": [(0, (-4,)), (17, (14,)), (27, (-14,)), (37, (14,)), (47, (-14,)), (66, (0,)), (CALLS, (12,)), (98, (6,)), (126, (-4,))],
    "talons": [(0, HANGING), (66, (0, 0.10, 0.02, -8)), (CALLS, (0.02, 0.05, -0.07, 28)), (100, (0.02, 0.05, -0.06, 24)), (126, HANGING)], "toes": [(0, (0,)), (66, (-20,)), (CALLS, (30,)), (100, (26,)), (126, (0,))],
}, blows=[CALLS], main=[0, 12, 22, 32, 42, 52, 66, CALLS, 98, 112, 126], keys={
    "head": [(0, HEAD), (50, (-40, 0, 0)), (66, (-60, 0, 0)), (CALLS, (-16, 0, 0)), (90, (-20, 9, 0)), (102, (-20, -7, 0)), (126, HEAD)], "jaw": [(0, REST), (62, (-4, 0, 0)), (CALLS - 4, (-42, 0, 0)), (88, (-36, 0, 0)), (100, (-40, 0, 0)), (116, REST)],
    "tail_root": [(0, TAIL), (66, (-34, 0, 0)), (CALLS, (-20, 0, 0)), (126, TAIL)], **both("vane", [(0, VANE), (70, (0, -4, 0)), (CALLS, (0, -18, 0)), (102, (0, -16, 0)), (126, VANE)]),
})


# Brought down: it lies on its belly with its wings on the ground, shakes its head and tries in vain to get up.
DAZE = 120
SPRAWLED, SPRAWLED_L = (-12, 10, -6, 34, 4, 4), (-13, -4, -10, 12, 4, 4)
FLAT = (0.05, 0.315, 0.170, -86)
DAZED = move(DAZE, {
    "body": [(0, (0, FLOOR, 0)), (34, (0, FLOOR, 0)), (52, (0, FLOOR + 0.07, 0.02)), (66, (0, FLOOR, 0)), (96, (0, FLOOR + 0.02, 0))],
    "lean": [(0, (3, 0, -5)), (34, (4, 0, -5)), (52, (15, 0, 3)), (66, (3, 0, 5)), (92, (4, 0, -2))],
    "wing": [(0, SPRAWLED), (34, SPRAWLED), (50, (10, 14, -4, 40, -16, 6)), (64, SPRAWLED), (90, (0, 12, -6, 38, -4, 4))], "wing_l": [(0, SPRAWLED_L), (36, SPRAWLED_L), (54, (16, 6, -6, 26, -14, 6)), (68, SPRAWLED_L)],
    "tips": [(0, (0,)), (56, (-8,)), (70, (4,))], "talons": [(0, FLAT)], "toes": [(0, (-84,)), (52, (-60,)), (76, (-84,))],
}, True, keys={
    "head": [(0, (-2, 8, 10)), (20, (-6, -14, -8)), (40, (-2, 10, 10)), (54, (-24, 0, 0)), (70, (-2, -10, -8)), (92, (-7, 12, 8))], "jaw": [(0, (-14, 0, 0)), (54, (-28, 0, 0)), (80, (-10, 0, 0))],
    "tail_root": [(0, (2, 0, 0)), (52, (-6, 0, 0)), (70, (4, 0, 0))], "tail_tip": [(0, (-2, 0, 0))], "vane_r": [(0, (0, -8, 0))], "vane_l": [(0, (0, 2, 0))],
})


def ending(last, falls):
    """How it comes to lie for good, on its back with one wing under it. [falls] are the first keys of each part."""
    lies, over = (0, FLOOR + 0.02, 0.05), (4, 0, 172)
    spread, crumpled = (-9, -6, -10, 4, 0, 0), (-24, 30, -10, 66, 4, 0)
    limp, limp_l = (0.02, 0.10, 0.02, -30), (0.03, 0.14, -0.06, 6)
    ends = {
        "body": [(last - 38, (0, FLOOR + 0.34, 0.02)), (last - 24, lies, HIT), (last, lies)], "lean": [(last - 38, (-6, 0, 118)), (last - 24, over, HIT), (last, over)],
        "wing": [(last - 38, (20, 10, 0, 30, 0, 0)), (last - 20, spread), (last, spread)], "wing_l": [(last - 38, (-72, 34, -16, 64, -10, 0)), (last - 20, crumpled), (last, crumpled)],
        "tips": [(last - 38, (-12,)), (last - 18, (6,)), (last, (0,))], "talons": [(last - 34, (0, 0.10, -0.08, 20)), (last - 12, limp), (last, limp)], "talons_l": [(last - 34, (0, 0.10, 0, -10)), (last - 10, limp_l), (last, limp_l)],
        "toes": [(last - 34, (24,)), (last - 8, (-30,)), (last, (-28,))],
    }
    return {part: falls.get(part, falls.get(part.removesuffix("_l"), [])) + keys for part, keys in ends.items()}


# Struck down out of the air: it is thrown over backwards and drops.
DEFEAT = move(66, ending(66, {
    "body": [(0, (0, 0, 0)), (10, (0, 0.12, 0.05))], "lean": [(0, LEAN), (12, (52, 0, 24))],
    "wing": [(0, (50, 8, 0, 12, -8, 0)), (10, (66, 0, 0, 0, 6, 10))], "tips": [(0, (-4,))], "talons": [(0, HANGING)], "toes": [(0, (0,))],
}), main=[0, 10, 20, 28, 42, 48, 66], keys={
    "head": [(0, HEAD), (10, (-50, 10, 0)), (28, (10, 0, 20)), (46, (-12, 24, 0)), (66, (-14, 28, 0))], "jaw": [(0, REST), (8, (-38, 0, 0)), (40, (-10, 0, 0)), (66, (-20, 0, 0))],
    "tail_root": [(0, TAIL), (20, (-10, 0, 0)), (46, (4, 0, 0)), (66, (2, 0, 0))], "vane_r": [(0, VANE), (50, (0, -10, 0)), (66, (0, -8, 0))], "vane_l": [(0, VANE_L), (50, (0, 6, 0)), (66, (0, 6, 0))],
})
# The same for one that already lies on the ground: the blow turns it over.
DEFEAT_LYING = move(60, ending(60, {
    "body": [(0, (0, FLOOR, 0)), (10, (0, FLOOR + 0.34, 0))], "lean": [(0, (3, 0, -5)), (8, (4, 0, 8))], "wing": [(0, SPRAWLED)], "wing_l": [(0, SPRAWLED_L), (8, (-20, 10, -10, 40, 0, 0))], "tips": [(0, (0,))], "talons": [(0, FLAT)], "toes": [(0, (-84,))],
}), main=[0, 12, 22, 36, 42, 60], keys={
    "head": [(0, (-2, 8, 10)), (10, (-30, 0, 0)), (40, (-12, 24, 0)), (60, (-14, 28, 0))], "jaw": [(0, (-14, 0, 0)), (8, (-38, 0, 0)), (60, (-20, 0, 0))],
    "tail_root": [(0, (2, 0, 0)), (18, (-12, 0, 0)), (60, (2, 0, 0))], "vane_r": [(0, (0, -8, 0)), (60, (0, -8, 0))], "vane_l": [(0, (0, 2, 0)), (60, (0, 6, 0))],
})


# Thrown up or over an edge: quick beats, until it has caught itself.
FLURRY = 24
FALL = move(FLURRY, {
    "body": bobbing(0, FLURRY, (0, 0.04, 0), 0.04), "lean": swaying(FLURRY, (34, 0, 0), (4, 0, 3), 1, 0.1), "wing": beating(0, FLURRY, 62, -34), "tips": bending(0, FLURRY, size=1.3), "talons": [(0, (0.02, 0.06, -0.06, 20))], "toes": [(0, (20,))],
}, True, keys={"head": [(0, (-34, 0, 0))], "jaw": [(0, (-16, 0, 0))], "tail_root": swaying(FLURRY, (-24, 0, 0), (8, 0, 0), 1, 0.25), **both("vane", [(0, (0, -12, 0))])})
CLIMB = move(36, {
    "body": [(0, (0, 0, 0)), (14, (0, 0.14, 0)), (36, (0, 0, 0))], "lean": [(0, LEAN), (12, (44, 0, 0)), (36, LEAN)],
    "wing": [(0, (50, 8, 0, 12, -8, 0)), (9, (-32, -14, -10, 4, 6, -8)), (18, (16, 16, -6, 40, -20, 10)), (36, (50, 8, 0, 12, -8, 0))], "tips": [(0, (-4,)), (6, (16,)), (14, (-14,)), (36, (-4,))], "talons": [(0, HANGING), (14, (0, 0.12, 0, 0)), (36, HANGING)],
}, main=[0, 9, 18, 27, 36], keys={"head": [(0, HEAD), (12, (-42, 0, 0)), (36, HEAD)], "tail_root": [(0, TAIL), (12, (-30, 0, 0)), (36, TAIL)]})

MOVES = {"ready": READY, "walk": WALKING, "run": RUNNING, "dive": DIVE, "clutch": CLUTCH, "gust": GUST, "soar": SOAR, "screech": SCREECH, "dazed": DAZED, "defeat": DEFEAT, "defeat_lying": DEFEAT_LYING, "fall": FALL, "climb": CLIMB}
