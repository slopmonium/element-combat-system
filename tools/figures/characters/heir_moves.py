"""Moves that all three Heirs share, for bodies and weapons of different sizes: taking the crown, giving an order,
reeling and falling. Each of their own files says how the rest is done."""
from dataclasses import dataclass, field

from kit.moves.loops import drifting
from kit.moves.poses import HIT, REST, Keyed

GROUND = 0.01 ## how high the ball of a foot is that stands


@dataclass(frozen=True)
class Bearing:
    ## How high the hips are while it stands straight, in metres.
    hips: float
    ## Where the weapon's hand and point are while it reels.
    droops: tuple
    ## The left hand while there is nothing for it to do, and which way it points: at the side, or behind a shield.
    idle: tuple = ((-0.330, 0.900, -0.060), (0.10, -0.55, -0.80))
    ## The same while the body lies on the ground.
    lies: tuple = ((-0.300, 0.060, -0.980), (0.15, 0.0, -0.98))
    ## Keys that are different for whoever takes the crown, goes down or gives orders some other way.
    taking: dict = field(default_factory=dict)
    falling: dict = field(default_factory=dict)
    ordering: dict = field(default_factory=dict)

    def up(self, height):
        """A height on the eldest, for this one."""
        return height * self.hips / 0.979


def still(pose):
    """One pose for a whole move."""
    return {part: [(0, value)] for part, value in pose.items()}


def along(rows):
    """Keys for a weapon in both hands, which may slide along it: rows of a frame, the place of the right hand, where the
    weapon points, how far ahead of the right hand the left one holds it, in metres, and maybe HIT."""
    keys = {"hand": [], "aim": [], "left": [], "left_aim": []}
    for frame, hand, aim, ahead, *hit in rows:
        size = sum(part * part for part in aim) ** 0.5
        other = tuple(at + ahead * part / size for at, part in zip(hand, aim))
        for name, value in (("hand", hand), ("aim", aim), ("left", other), ("left_aim", aim)):
            keys[name].append((frame, value, *hit))
    return keys


def fall(b):
    """Everything that is loose streams up, and the weapon is held away from the body."""
    return [Keyed(0, still({
        "hips": (0.0, b.up(0.960), 0.02), "pelvis": (-4, -10, 2), "chest": (-14, -14, 4), "head": (-12, -2, 0), "hold": 0,
        "hand": (0.52, b.up(1.34), -0.12), "aim": (0.42, 0.88, -0.10), "flat": (0.90, -0.40, 0.10), "elbow_r": (0.30, -0.85, 0.40),
        "left": (-0.46, b.up(1.48), -0.22), "left_aim": (-0.30, 0.75, -0.55), "left_flat": (0.80, 0.0, -0.45), "elbow_l": (-0.75, -0.60, 0.30),
        "ball_l": (-0.13, 0.36, -0.26), "sole_l": (-20, 4, 0), "ball_r": (0.14, 0.05, 0.24), "sole_r": (-56, -14, 0)})), drifting(48)]


def dazed(b):
    """The head goes round, the knees give way, and only pride keeps it on its feet."""
    hand, aim = b.droops
    left, left_aim = b.idle
    near, far = (hand[0], hand[1] + 0.015, hand[2] + 0.03), (hand[0] - 0.03, hand[1] - 0.015, hand[2] - 0.03)
    return Keyed(96, loop=True, main=list(range(0, 97, 12)), keys={
        "hips": [(0, (0.030, b.up(0.835), 0.030)), (24, (0.0, b.up(0.860), 0.0)), (48, (-0.030, b.up(0.835), 0.030)), (72, (0.0, b.up(0.820), 0.055))],
        "pelvis": [(0, (-6, -20, -4)), (24, (-10, -14, 0)), (48, (-6, -8, 4)), (72, (-2, -14, 0))],
        "chest": [(0, (-22, -22, -9)), (27, (-33, -14, 0)), (51, (-22, -6, 9)), (75, (-12, -14, 0))],
        "head": [(0, (-16, -8, -13)), (33, (-27, 0, 0)), (57, (-16, 8, 13)), (81, (-2, 0, 0))],
        "hold": [(0, 0)], "hand": [(0, near), (48, far)], "aim": [(0, aim)], "flat": [(0, (0.95, 0.0, 0.05))], "elbow_r": [(0, (0.75, -0.20, 0.60))],
        "left": [(0, (left[0], left[1] - 0.02, left[2] - 0.12)), (27, (left[0] + 0.02, left[1] - 0.05, left[2] - 0.19)), (51, (left[0] - 0.02, left[1] - 0.02, left[2] - 0.12)), (75, (left[0], left[1], left[2] - 0.05))],
        "left_aim": [(0, left_aim)], "elbow_l": [(0, (-0.75, -0.15, 0.60))],
        "ball_l": [(0, (-0.17, GROUND, -0.17))], "sole_l": [(0, (0, 18, 0))], "ball_r": [(0, (0.20, GROUND, 0.10))], "sole_r": [(0, (0, -36, 0))],
    })


def defeat(b):
    """It goes down on its knees, reaches once more for what it takes to be there, and falls on its face."""
    (left, left_aim), prone = b.lies, b.up(0.135)
    keys = {
        "hips": [(0, REST), (9, (0.03, b.up(0.900), 0.090)), (20, (0.02, b.up(0.700), 0.060)), (28, (0.01, b.up(0.450), 0.040), HIT), (34, (0.01, b.up(0.475), 0.030)), (54, (0.0, b.up(0.480), -0.010)), (66, (0.0, b.up(0.330), -0.120)), (76, (0.0, prone, -0.200), HIT), (110, (0.0, prone, -0.200))],
        "pelvis": [(0, REST), (9, (10, -24, 0)), (28, (-6, -10, 0)), (54, (-10, -4, 0)), (66, (-50, 0, 0)), (76, (-86, 0, 0), HIT), (110, (-86, 0, 0))],
        "chest": [(0, REST), (9, (18, -26, 6)), (28, (-24, -8, 0), HIT), (36, (-16, -10, 0)), (54, (-18, -24, 0)), (66, (-56, -14, 0)), (76, (-88, 0, 0), HIT), (80, (-83, 0, 0)), (86, (-88, 0, 0)), (110, (-88, 0, 0))],
        "head": [(0, REST), (9, (22, -6, 4)), (30, (-24, 0, 0)), (42, (6, 0, 0)), (56, (10, 0, 0)), (68, (-20, 0, 0)), (77, (-46, 20, 0), HIT), (110, (-48, 22, 0))],
        "hold": [(0, 0)],
        "hand": [(0, REST), (9, (0.420, b.up(1.080), 0.020)), (28, (0.400, b.up(0.560), -0.180), HIT), (54, (0.400, b.up(0.560), -0.230)), (66, (0.440, 0.330, -0.500)), (76, (0.460, 0.070, -0.700), HIT), (110, (0.460, 0.070, -0.700))],
        "aim": [(0, REST), (9, (0.40, 0.70, -0.30)), (28, (0.30, 0.10, -0.95)), (54, (0.26, 0.04, -0.96)), (76, (0.06, 0.0, -1.0)), (110, (0.06, 0.0, -1.0))],
        "flat": [(0, REST), (28, (0.10, 0.99, 0.10)), (110, (0.0, 1.0, 0.0))], "elbow_r": [(0, REST), (28, (0.85, 0.20, 0.45)), (76, (0.85, 0.45, 0.20)), (110, (0.85, 0.45, 0.20))],
        "left": [(0, REST), (9, (-0.400, b.up(1.080), -0.060)), (28, (-0.300, b.up(0.560), -0.260)), (46, (-0.120, b.up(1.080), -0.560)), (55, (-0.110, b.up(1.060), -0.600)), (66, (-0.220, 0.520, -0.800)), (76, left, HIT), (110, left)],
        "left_aim": [(0, REST), (9, (-0.40, 0.50, -0.70)), (28, (0.0, -0.30, -0.95)), (46, (0.10, 0.25, -0.96)), (76, left_aim), (110, left_aim)], "left_flat": [(0, REST), (46, (0.90, 0.0, 0.10)), (110, (0.95, 0.0, 0.15))],
        "elbow_l": [(0, REST), (28, (-0.85, 0.0, 0.45)), (46, (-0.80, -0.55, 0.10)), (76, (-0.85, 0.45, 0.20)), (110, (-0.85, 0.45, 0.20))], "left_curl": [(0, 1.0), (28, 0.6), (46, -0.1), (76, 0.2), (110, 0.2)],
        "ball_l": [(0, REST), (8, (-0.16, 0.05, -0.02)), (16, (-0.16, GROUND, 0.12)), (28, (-0.15, 0.035, 0.40), HIT), (56, (-0.15, 0.035, 0.40)), (76, (-0.12, 0.035, 0.66)), (110, (-0.12, 0.035, 0.66))],
        "sole_l": [(0, REST), (16, (-30, 12, 0)), (28, (-88, 8, 0)), (76, (-120, 8, 0)), (110, (-120, 8, 0))],
        "ball_r": [(0, REST), (14, (0.19, GROUND, 0.16)), (28, (0.16, 0.035, 0.42), HIT), (56, (0.16, 0.035, 0.42)), (76, (0.14, 0.035, 0.66)), (110, (0.14, 0.035, 0.66))],
        "sole_r": [(0, REST), (14, (-30, -26, 0)), (28, (-88, -8, 0)), (76, (-120, -8, 0)), (110, (-120, -8, 0))],
    }
    return Keyed(110, main=[0, 8, 18, 28, 40, 54, 64, 76, 84, 110], keys=keys | b.falling)


def taking(b):
    """On one knee it takes the crown from the ground, rises, holds it up for everybody to see, and sets it on its own head.
    The first beat is when it has hold of it, and the second when it wears it."""
    keys = {
        "hips": [(0, REST), (12, (0.0, b.up(0.740), 0.0)), (24, (0.01, b.up(0.425), 0.0), HIT), (36, (0.01, b.up(0.420), -0.01)), (52, (0.01, b.up(0.700), 0.0)), (66, (0.0, b.up(0.955), 0.0)), (88, (0.0, b.up(0.960), 0.0)), (100, (0.0, b.up(0.950), 0.01)), (120, REST)],
        "pelvis": [(0, REST), (24, (-24, -12, 0)), (36, (-24, -12, 0)), (66, (2, -6, 0)), (100, (2, -8, 0)), (120, REST)],
        "chest": [(0, REST), (12, (-34, -12, 0)), (25, (-62, -26, 0)), (36, (-60, -26, 0)), (52, (-26, -14, 0)), (66, (9, -4, 0)), (80, (10, -4, 0)), (92, (4, -4, 0)), (104, (8, -8, 0)), (120, REST)],
        "head": [(0, REST), (14, (-24, 0, 0)), (36, (-20, 0, 0)), (54, (6, 0, 0)), (70, (22, 6, 0)), (80, (20, 6, 0)), (88, (-8, 0, 0)), (94, (-9, 0, 0)), (106, (8, 0, 0)), (120, REST)],
        "hold": [(0, 0)],
        "hand": [(0, REST), (24, (0.420, b.up(0.620), 0.060)), (36, (0.420, b.up(0.620), 0.060)), (66, (0.420, b.up(1.000), 0.080)), (100, (0.420, b.up(1.000), 0.070)), (120, REST)],
        "aim": [(0, REST), (24, (0.55, 0.45, 0.70)), (36, (0.55, 0.45, 0.70)), (66, (0.40, 0.88, 0.25)), (100, (0.40, 0.88, 0.25)), (120, REST)], "flat": [(0, REST), (30, (0.80, -0.50, -0.20)), (120, REST)],
        "elbow_r": [(0, REST), (30, (0.80, -0.10, 0.60)), (62, (0.60, -0.75, 0.25)), (100, (0.60, -0.75, 0.25)), (120, REST)],
        "left": [(0, REST), (12, (-0.240, b.up(0.760), -0.420)), (26, (-0.150, 0.200, -0.560)), (36, (-0.150, 0.190, -0.560)), (50, (-0.160, b.up(0.900), -0.500)), (62, (-0.170, b.up(1.720), -0.320)), (70, (-0.150, b.up(1.950), -0.150)), (80, (-0.150, b.up(1.950), -0.140)), (88, (-0.175, b.up(1.795), -0.080), HIT), (94, (-0.180, b.up(1.790), -0.080)), (106, (-0.340, b.up(1.250), -0.200)), (120, REST)],
        "left_aim": [(0, REST), (14, (0.10, -0.60, -0.80)), (36, (0.10, -0.70, -0.70)), (52, (0.10, 0.10, -0.99)), (66, (0.20, 0.80, -0.55)), (80, (0.25, 0.90, -0.30)), (90, (0.60, 0.65, -0.30)), (104, (0.10, 0.10, -0.98)), (120, REST)],
        "left_flat": [(0, REST), (30, (0.95, 0.0, 0.10)), (90, (0.80, -0.60, 0.10)), (120, REST)], "elbow_l": [(0, REST), (30, (-0.90, 0.10, 0.35)), (66, (-0.95, -0.25, -0.05)), (92, (-0.95, 0.10, 0.10)), (120, REST)],
        "left_curl": [(0, 1.0), (14, -0.1), (24, 0.1), (28, 0.7), (88, 0.7), (94, 0.0), (120, 1.0)],
        "ball_l": [(0, REST), (8, (-0.15, 0.06, -0.24)), (18, (-0.15, GROUND, -0.32), HIT), (74, (-0.15, GROUND, -0.32)), (82, (-0.15, 0.04, -0.26)), (90, REST)], "sole_l": [(0, REST), (18, (0, 10, 0)), (74, (0, 10, 0)), (90, REST)],
        "ball_r": [(0, REST), (10, (0.18, 0.05, 0.20)), (22, (0.17, 0.040, 0.36), HIT), (42, (0.17, 0.040, 0.36)), (54, (0.18, 0.06, 0.18)), (62, REST)], "sole_r": [(0, REST), (22, (-70, -12, 0)), (42, (-70, -12, 0)), (62, REST)],
    }
    return Keyed(120, blows=[30, 88], main=[0, 12, 24, 30, 36, 52, 66, 80, 88, 94, 106, 120], keys=keys | b.taking)


def command(b, sinks=0.0):
    """The weapon goes up where everybody can see it, stays there, and comes down on whom the others shall strike."""
    left, left_aim = b.idle
    keys = {
        "hips": [(0, REST), (14, (0.02, b.up(0.860), 0.030)), (34, (0.0, b.up(0.965), 0.0)), (64, (0.0, b.up(0.968), 0.010)), (74, (0.0, b.up(0.885), -0.110), HIT), (80, (0.0, b.up(0.870), -0.120)), (100, (0.0, b.up(0.880), -0.110)), (126, REST)],
        "pelvis": [(0, REST), (14, (-4, -30, 0)), (36, (3, -14, 0)), (64, (4, -18, 0)), (74, (-4, 12, 0), HIT), (100, (-4, 12, 0)), (126, REST)],
        "chest": [(0, REST), (14, (-10, -36, -4)), (37, (10, -10, 0)), (64, (12, -20, 0)), (74, (-10, 26, 0), HIT), (80, (-13, 30, 0)), (100, (-11, 28, 0)), (126, REST)],
        "head": [(0, REST), (14, (-6, -8, 0)), (40, (14, 0, 0)), (62, (14, 0, 0)), (75, (-3, 2, 0)), (100, (-3, 2, 0)), (126, REST)],
        "hold": [(0, 0)],
        "hand": [(0, REST), (14, (0.420, b.up(1.080), -0.120)), (26, (0.380, b.up(1.560), -0.160)), (37, (0.240, b.up(1.960), -0.060)), (64, (0.240, b.up(1.965), -0.040)), (69, (0.250, b.up(1.800), -0.360)), (74, (0.180, b.up(1.400), -0.660), HIT), (80, (0.180, b.up(1.380), -0.650)), (100, (0.180, b.up(1.385), -0.645)), (114, (0.300, b.up(1.200), -0.400)), (126, REST)],
        "aim": [(0, REST), (14, (0.35, 0.90, 0.20)), (26, (0.15, 0.98, 0.05)), (37, (0.0, 1.0, 0.03)), (64, (0.02, 0.98, 0.18)), (69, (0.02, 0.80, -0.60)), (74, (-0.04, 0.02, -1.0), HIT), (100, (-0.04, 0.03, -1.0)), (114, (0.10, 0.85, -0.50)), (126, REST)],
        "flat": [(0, REST), (30, (1.0, 0.0, 0.0)), (100, (1.0, 0.0, 0.0)), (126, REST)], "elbow_r": [(0, REST), (30, (0.90, -0.30, 0.10)), (64, (0.95, 0.0, 0.10)), (74, (0.80, -0.55, 0.10)), (100, (0.80, -0.55, 0.10)), (126, REST)],
        "left": [(0, REST), (20, left), (64, left), (76, (left[0] - 0.02, left[1] + 0.03, left[2] + 0.10)), (100, (left[0] - 0.02, left[1] + 0.03, left[2] + 0.10)), (126, REST)], "left_aim": [(0, REST), (20, left_aim), (100, left_aim), (126, REST)], "elbow_l": [(0, REST), (20, (-0.80, -0.20, 0.55)), (100, (-0.80, -0.20, 0.55)), (126, REST)],
        "ball_l": [(0, REST), (62, REST), (68, (-0.14, 0.07, -0.30)), (73, (-0.13, GROUND, -0.42), HIT), (106, (-0.13, GROUND, -0.42)), (113, (-0.14, 0.05, -0.30)), (120, REST)], "sole_l": [(0, REST), (68, (12, 6, 0)), (73, (0, 6, 0)), (106, (0, 6, 0)), (120, REST)],
        "ball_r": [(0, REST), (70, REST), (76, (0.19, GROUND, 0.20)), (102, (0.19, GROUND, 0.20)), (110, REST)], "sole_r": [(0, REST), (68, REST), (76, (-34, -26, 0)), (102, (-34, -26, 0)), (112, REST)],
    }
    return Keyed(126, blows=[74], main=[0, 12, 24, 36, 50, 64, 74, 80, 100, 126], keys=keys | b.ordering)


def shared(b):
    return {"fall": fall(b), "dazed": dazed(b), "defeat": defeat(b), "taking": taking(b), "command": command(b)}
