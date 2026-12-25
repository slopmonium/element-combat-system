"""How the team drinks from still water. They go down on the right knee, scoop up a hand full, and
drink with the head laid back. What they carry is out of the way meanwhile. Rusk laps like an
animal instead, and Oma bends down behind her shield, which is why both have a move of their own."""
from kit.moves.poses import REST, Keyed

LAST = 174 ## frames: 2.9 seconds, as the ability lasts
DOWN, UP = 34, 136 ## when they are on their knee, and when they begin to rise
SWALLOWED = 105 ## when the water does them good
GROUND = 0.01


def held(value, begin=DOWN - 6, end=UP + 2):
    """Keys of a part that goes to one place, waits there and returns."""
    return [(0, REST), (begin, value), (end, value), (LAST, REST)]


## Down on the right knee, the left foot flat on the ground.
LEGS = {
    "ball_l": [(0, REST), (8, REST), (16, (-0.15, 0.06, -0.27)), (25, (-0.16, GROUND, -0.32)), (142, (-0.16, GROUND, -0.32)), (153, (-0.15, 0.04, -0.26)), (164, REST)],
    "sole_l": [(0, REST), (25, (0, 8, 0)), (142, (0, 8, 0)), (164, REST)],
    "ball_r": [(0, REST), (12, (0.17, 0.05, 0.28)), (24, (0.17, 0.045, 0.43)), (138, (0.17, 0.045, 0.43)), (150, (0.18, 0.06, 0.28)), (162, REST)],
    "sole_r": [(0, REST), (12, (-34, -26, 0)), (24, (-72, -14, 0)), (138, (-72, -14, 0)), (162, REST)],
}
TRUNK = {
    "hips": [(0, REST), (16, (0.01, 0.720, 0.03)), (DOWN, (0.02, 0.480, 0.03)), (50, (0.02, 0.440, 0.00)), (64, (0.02, 0.440, 0.00)), (86, (0.02, 0.490, 0.05)), (118, (0.02, 0.490, 0.05)), (UP, (0.02, 0.500, 0.03)), (154, (0.01, 0.730, 0.01)), (LAST, REST)],
    "head": [(0, REST), (DOWN, (-10, 0, 0)), (54, (-16, 0, 0)), (66, (-14, 0, 0)), (84, (-2, 0, 0)), (100, (16, 0, 0)), (114, (18, 0, 0)), (128, (-6, 0, 0)), (LAST, REST)],
}


def scooping(side, carried, mouth=(0.0, 1.03, -0.24), reach=(0.00, 0.22, -0.66)):
    """The whole move for a hand, "l" or "r", and what the rest of them does meanwhile. Places are for
    the left hand."""
    way = 1 if side == "l" else -1
    turned = lambda x, y, z: (way * x, y, z)
    hand, prefix = ("left", "left_") if side == "l" else ("hand", "")
    water, over, lips = turned(*reach), turned(reach[0] - 0.05, reach[1] + 0.26, reach[2] + 0.12), turned(*mouth)
    lean = lambda x, y: (x, way * y, 0)
    return Keyed(LAST, keys=LEGS | TRUNK | {
        "pelvis": [(0, REST), (DOWN, lean(-10, -10)), (54, lean(-22, -16)), (66, lean(-20, -16)), (88, lean(-2, -6)), (120, lean(0, -6)), (UP, lean(-6, -10)), (LAST, REST)],
        "chest": [(0, REST), (DOWN, lean(-26, -14)), (54, lean(-58, -26)), (66, lean(-54, -26)), (88, lean(-12, -8)), (108, lean(-2, -6)), (120, lean(-4, -6)), (UP, lean(-16, -10)), (LAST, REST)],
        hand: [(0, REST), (18, turned(-0.24, 0.74, -0.42)), (38, over), (54, water), (62, water), (74, over), (92, lips), (112, (lips[0], lips[1] + 0.03, lips[2] + 0.01)), (128, turned(-0.18, 0.72, -0.40)), (LAST, REST)],
        prefix + "aim": [(0, REST), (38, turned(1.0, 0.05, 0.15)), (54, turned(1.0, 0.0, 0.25)), (92, turned(1.0, 0.10, 0.10)), (112, turned(1.0, 0.10, 0.10)), (LAST, REST)],
        prefix + "flat": [(0, REST), (38, (0.0, 0.8, -0.6)), (54, (0.0, 0.9, -0.4)), (92, (0.0, 0.6, 0.8)), (112, (0.0, 0.4, 0.9)), (LAST, REST)],
        "elbow_" + side: [(0, REST), (38, turned(-0.90, 0.10, 0.45)), (62, turned(-0.90, 0.10, 0.45)), (92, turned(-0.80, -0.55, -0.10)), (112, turned(-0.85, -0.45, -0.20)), (LAST, REST)],
        prefix + "curl": [(0, REST), (40, 0.05), (56, 0.40), (112, 0.45), (128, 0.10), (LAST, REST)],
    } | carried)
