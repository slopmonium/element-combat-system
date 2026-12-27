"""How the Oubliette moves. In its cage it is heavy: it wades, and its iron fists swing a moment after its arms. What
breaks out of there has waited for a long time: it is bent double, quick, and all claws. See kit/moves/poses.py."""
from characters.heir_moves import Bearing, shared
from characters.shedding import bared, spread, stepping_up, titled
from kit.moves.gait import Gait
from kit.moves.hanging import swinging
from kit.moves.loops import breathing
from kit.moves.pendulum import pendulum
from kit.moves.poses import HIT, REST, Altered, Keyed, by

GROUND = 0.03
DOWN = [(0, (0.0, -1.0, 0.0))]
WIDE = 1.25 ## how much further apart its feet are than those of an Heir

## Heavy and upright: what is inside leans on the bars, and the fists hang from its wrists.
READY = Altered({
    "hips": [(0, (0.0, 0.775, 0.02))], "pelvis": [(0, (-3, -8, 0))], "chest": [(0, (-9, -10, 0))], "head": [(0, (-8, 0, 0))],
    "ball_l": [(0, (-0.215, GROUND, -0.17))], "sole_l": [(0, (0, 12, 0))], "ball_r": [(0, (0.225, GROUND, 0.07))], "sole_r": [(0, (0, -24, 0))],
    "hold": [(0, 0)], "curl": [(0, 1.0)], "left_curl": [(0, 1.0)],
    "hand": [(0, (0.500, 0.800, -0.110))], "aim": DOWN, "flat": [(0, (0.0, 0.0, -1.0))], "elbow_r": [(0, (0.95, 0.10, 0.30))],
    "left": [(0, (-0.490, 0.810, -0.260))], "left_aim": DOWN, "left_flat": [(0, (0.0, 0.0, -1.0))], "elbow_l": [(0, (-0.95, 0.10, 0.30))],
})


def _wading(last, begin):
    """A fist on its chain: it swings from the wrist, later and further than the arm."""
    side = 1 if begin else -1
    return pendulum(last, behind=(side * 0.10, -0.92, 0.38), low=(side * 0.05, -1.0, 0.0), ahead=(side * 0.10, -0.90, -0.42), late=5, begin=begin)


ARMS = {
    "hold": [(0, 0)], "hand": pendulum(32, behind=(0.520, 0.800, 0.170), low=(0.530, 0.775, -0.040), ahead=(0.500, 0.820, -0.260), begin=0.5), "aim": _wading(32, 0.5), "flat": [(0, (0.0, 0.0, -1.0))], "elbow_r": [(0, (0.95, 0.10, 0.45))],
    "left": pendulum(32, behind=(-0.520, 0.800, 0.170), low=(-0.530, 0.775, -0.040), ahead=(-0.500, 0.820, -0.260)), "left_aim": _wading(32, 0.0), "left_flat": [(0, (0.0, 0.0, -1.0))], "elbow_l": [(0, (-0.95, 0.10, 0.45))],
}

## The cage goes from side to side like a bell, and comes down with every step.
WALK = Gait(stride=1.16, stance=0.60, reach=0.33, width=0.170, height=0.752, bounce=0.024, sway=0.050, twist=8, turn=9, drop=5, bend=6, hips_lean=-3, lean=-10, head=-4, nod=2.5, follow=0.2, lag=0.05,
            shrug=3, sole=GROUND, lift=0.085, toes=14, push=30, kick=8, toe_out=14).keyed(ARMS)
RUN = Gait(stride=1.70, stance=0.46, reach=0.36, width=0.160, height=0.742, bounce=0.036, lowest=0.10, sway=0.046, twist=11, turn=12, drop=6, bend=7, hips_lean=-6, lean=-20, head=0, nod=4, follow=0.2, lag=0.05,
           shrug=4, sole=GROUND, lift=0.130, toes=10, push=38, kick=14, toe_out=12).keyed(ARMS)

## The right fist flies out on its chain and all the way around, and the left one goes along behind it.
SWING = Keyed(126, blows=[64], main=[0, 14, 30, 48, 57, 61, 64, 68, 76, 92, 108, 126], keys={
    "hips": [(0, REST), (22, (0.05, 0.735, 0.050)), (50, (0.06, 0.715, 0.070)), (64, (0.0, 0.735, -0.100), HIT), (72, (-0.03, 0.710, -0.110)), (92, (-0.03, 0.720, -0.090)), (126, REST)],
    "pelvis": [(0, REST), (22, (-2, -38, 0)), (50, (-2, -50, 0)), (63, (-4, 14, 0), HIT), (72, (-4, 34, 0)), (92, (-4, 30, 0)), (126, REST)],
    "chest": [(0, REST), (24, (-6, -62, -8)), (52, (-4, -80, -10)), (64, (-12, 16, 2), HIT), (74, (-16, 60, 8)), (92, (-14, 54, 6)), (126, REST)],
    "head": [(0, REST), (50, (-6, -12, 0)), (64, (-6, 4, 0)), (92, (-6, 8, 0)), (126, REST)],
    "hand": [(0, REST), (20, (0.640, 0.930, 0.140)), (46, (0.560, 1.040, 0.400)), (54, (0.640, 1.030, 0.300)), (60, (0.760, 1.020, -0.220)), (64, (0.330, 0.980, -0.700), HIT), (69, (-0.200, 0.950, -0.700)), (76, (-0.420, 0.930, -0.520)), (92, (-0.400, 0.880, -0.500)), (108, (0.160, 0.830, -0.600)), (126, REST)],
    "aim": [(0, REST), (20, (0.65, -0.60, 0.45)), (46, (0.45, -0.35, 0.82)), (54, (0.70, -0.10, 0.70)), (60, (0.98, 0.0, 0.10)), (64, (0.45, -0.02, -0.89), HIT), (69, (-0.40, -0.02, -0.92)), (76, (-0.95, -0.10, -0.25)), (92, (-0.45, -0.85, -0.20)), (108, (0.10, -0.98, -0.10)), (126, REST)],
    "flat": [(0, REST), (46, (0.0, 0.92, 0.38)), (76, (0.0, 0.98, 0.0)), (100, (0.0, 0.40, -0.90)), (126, REST)], "elbow_r": [(0, REST), (46, (0.70, 0.30, 0.55)), (64, (0.80, -0.50, 0.10)), (80, (0.55, -0.70, -0.40)), (126, REST)],
    "left": [(0, REST), (24, (-0.300, 0.860, -0.560)), (50, (-0.240, 0.880, -0.600)), (64, (-0.660, 0.940, 0.050)), (74, (-0.520, 0.920, 0.360)), (92, (-0.540, 0.850, 0.260)), (126, REST)],
    "left_aim": [(0, REST), (50, (0.20, -0.95, -0.15)), (64, (-0.92, -0.25, -0.20)), (74, (-0.60, -0.30, 0.74)), (92, (-0.15, -0.95, 0.20)), (126, REST)], "elbow_l": [(0, REST), (50, (-0.85, 0.30, 0.0)), (74, (-0.70, 0.20, 0.60)), (126, REST)],
    "ball_l": [(0, REST), (48, REST), (56, (-0.210, 0.100, -0.320)), (62, (-0.205, GROUND, -0.400), HIT), (98, (-0.205, GROUND, -0.400)), (106, (-0.210, 0.080, -0.270)), (116, REST)], "sole_l": [(0, REST), (56, (12, 8, 0)), (62, (0, 14, 0)), (98, (0, 14, 0)), (116, REST)],
    "ball_r": [(0, REST), (66, (0.225, GROUND, 0.130)), (98, (0.225, GROUND, 0.130)), (112, REST)], "sole_r": [(0, REST), (50, (0, -44, 0)), (66, (-28, -14, 0)), (98, (-26, -16, 0)), (112, REST)],
})

## Both fists go up behind the cage and come down together.
SLAM = Keyed(150, blows=[84], planted=[(84, 108)], main=[0, 16, 34, 52, 70, 76, 80, 84, 90, 108, 126, 150], keys={
    "hips": [(0, REST), (20, (0.0, 0.670, 0.040)), (52, (0.0, 0.790, -0.010)), (72, (0.0, 0.800, -0.020)), (84, (0.0, 0.600, -0.060), HIT), (90, (0.0, 0.565, -0.060)), (108, (0.0, 0.580, -0.060)), (150, REST)],
    "pelvis": [(0, REST), (20, (-16, 0, 0)), (54, (6, 0, 0)), (72, (8, 0, 0)), (84, (-22, 0, 0), HIT), (108, (-22, 0, 0)), (150, REST)],
    "chest": [(0, REST), (20, (-36, 0, 0)), (54, (14, 0, 0)), (72, (18, 0, 0)), (84, (-48, 0, 0), HIT), (91, (-58, 0, 0)), (108, (-54, 0, 0)), (150, REST)],
    "head": [(0, REST), (54, (10, 0, 0)), (84, (-12, 0, 0)), (108, (-6, 0, 0)), (150, REST)],
    **{part: [(0, REST), (18, (side * 0.500, 0.640, -0.120)), (34, (side * 0.700, 1.100, -0.100)), (52, (side * 0.470, 1.760, 0.060)), (70, (side * 0.440, 1.790, 0.110)), (76, (side * 0.430, 1.700, -0.280)), (80, (side * 0.360, 1.240, -0.720)), (84, (side * 0.270, 0.560, -0.800), HIT), (108, (side * 0.270, 0.560, -0.800)), (124, (side * 0.420, 0.760, -0.480)), (150, REST)] for part, side in (("hand", 1), ("left", -1))},
    **{part: [(0, REST), (18, (0.0, -1.0, 0.0)), (34, (side * 0.80, -0.60, 0.05)), (52, (side * 0.10, 0.45, 0.89)), (70, (0.0, 0.10, 0.99)), (76, (0.0, 0.92, 0.38)), (80, (0.0, 0.35, -0.94)), (84, (-side * 0.06, -0.86, -0.50), HIT), (108, (-side * 0.06, -0.86, -0.50)), (124, (0.0, -1.0, -0.10)), (150, REST)] for part, side in (("aim", 1), ("left_aim", -1))},
    **{part: [(0, REST), (34, (0.0, 0.1, -1.0)), (70, (side * 0.1, 0.99, -0.10)), (80, (0.0, 0.94, 0.35)), (108, (0.0, 0.50, -0.86)), (150, REST)] for part, side in (("flat", 1), ("left_flat", -1))},
    **{part: [(0, REST), (16, (side * 0.70, -0.30, 0.65)), (24, (side * 0.20, -0.75, 0.65)), (38, (side * 0.20, -0.95, 0.25)), (52, (side * 0.80, -0.55, -0.10)), (70, (side * 0.95, 0.10, -0.25)), (84, (side * 0.95, 0.05, 0.25)), (108, (side * 0.95, 0.05, 0.25)), (150, REST)] for part, side in (("elbow_r", 1), ("elbow_l", -1))},
    "ball_l": [(0, REST), (16, (-0.225, GROUND, -0.070)), (120, (-0.225, GROUND, -0.070)), (134, (-0.220, 0.050, -0.120)), (144, REST)], "sole_l": [(0, REST), (16, (0, 18, 0)), (120, (0, 18, 0)), (144, REST)],
    "ball_r": [(0, REST), (16, (0.225, GROUND, -0.020)), (118, (0.225, GROUND, -0.020)), (140, REST)], "sole_r": [(0, REST), (16, (0, -18, 0)), (118, (0, -18, 0)), (140, REST)],
})


BARE_POSE = Keyed(1, loop=True, keys={
    "hips": [(0, (0.0, 0.700, 0.10))], "pelvis": [(0, (-22, -14, 0))], "chest": [(0, (-46, -20, 0))], "head": [(0, (-8, 4, 0))],
    "ball_l": [(0, (-0.200, GROUND, -0.24))], "sole_l": [(0, (0, 10, 0))], "ball_r": [(0, (0.215, GROUND, 0.22))], "sole_r": [(0, (-14, -26, 0))],
    "hold": [(0, 0)], "curl": [(0, 0.2)], "left_curl": [(0, 0.2)],
    "hand": [(0, (0.400, 0.620, -0.440))], "aim": [(0, (-0.2, 0.3, -0.95))], "flat": [(0, (0.0, 0.95, 0.30))], "elbow_r": [(0, (0.85, 0.20, 0.45))],
    "left": [(0, (-0.360, 0.560, -0.620))], "left_aim": [(0, (0.2, 0.3, -0.95))], "left_flat": [(0, (0.0, 0.95, 0.30))], "elbow_l": [(0, (-0.85, 0.20, 0.45))],
})
HELD = BARE_POSE.keys ## how it stands once it is out

## It lays its arms around itself and pushes, the bars groan, and then they fly.
FREED = 48
SHAKING = range(16, FREED - 4, 4)
BREAK_OUT = Keyed(100, blows=[FREED], main=[0, 8, 14, 22, 30, 38, 44, FREED, 54, 66, 82, 100], keys={
    "hips": [(0, REST), (12, (0.0, 0.690, 0.030)), *((frame, (0.008 if index % 2 else -0.008, 0.680, 0.030)) for index, frame in enumerate(SHAKING)), (FREED, (0.0, 0.810, 0.0), HIT), (56, (0.0, 0.800, 0.0)), (100, HELD["hips"][0][1])],
    "pelvis": [(0, REST), (12, (-14, 0, 0)), (44, (-16, 0, 0)), (FREED, (6, 0, 0), HIT), (58, (6, 0, 0)), (100, HELD["pelvis"][0][1])],
    "chest": [(0, REST), (12, (-34, 0, 0)), *((frame + 1, (-36, 4 if index % 2 else -4, 0)) for index, frame in enumerate(SHAKING)), (FREED, (16, 0, 0), HIT), (54, (20, 0, 0)), (64, (12, 0, 0)), (100, HELD["chest"][0][1])],
    "head": [(0, REST), (12, (-26, 0, 0)), *((frame + 2, (-28, -5 if index % 2 else 5, 0)) for index, frame in enumerate(SHAKING)), (FREED, (18, 0, 0), HIT), (62, (22, 0, 0)), (100, HELD["head"][0][1])],
    **{part: [(0, REST), (14, (side * 0.330, 0.800, -0.520)), (43, (side * 0.320, 0.810, -0.520)), (FREED, (side * 0.760, 1.450, -0.100), HIT), (54, (side * 0.800, 1.480, 0.020)), (66, (side * 0.780, 1.360, 0.0)), (100, HELD[part][0][1])] for part, side in (("hand", 1), ("left", -1))},
    **{part: [(0, REST), (43, (0.0, -1.0, 0.0)), (FREED, (side * 0.80, 0.60, 0.0)), (66, (side * 0.70, 0.50, -0.50)), (100, HELD[part][0][1])] for part, side in (("aim", 1), ("left_aim", -1))},
    **{part: [(0, REST), (43, REST), (66, (0.0, 0.70, 0.70)), (100, HELD[part][0][1])] for part in ("flat", "left_flat")},
    **{part: [(0, REST), (43, (side * 1.0, 0.0, 0.0)), (54, (side * 0.30, -0.90, 0.30)), (100, HELD[part][0][1])] for part, side in (("elbow_r", 1), ("elbow_l", -1))},
    **{part: [(0, 1.0), (43, 1.0), (50, -0.3), (70, -0.3), (100, 0.2)] for part in ("curl", "left_curl")},
    "ball_l": [(0, REST), (74, REST), (84, (-0.210, 0.080, -0.210)), (92, HELD["ball_l"][0][1])], "sole_l": [(0, REST), (92, HELD["sole_l"][0][1])],
    "ball_r": [(0, REST), (62, REST), (72, (0.220, 0.080, 0.150)), (80, HELD["ball_r"][0][1])], "sole_r": [(0, REST), (62, REST), (80, HELD["sole_r"][0][1])],
})

## It prowls with its hands almost on the ground.
PROWL = Gait(stride=1.10, stance=0.56, reach=0.31, width=0.140, height=0.690, bounce=0.020, sway=0.030, forward=0.08, twist=12, turn=13, drop=6, bend=5, hips_lean=-20, lean=-46, head=6, nod=3, follow=0.25, lag=0.05,
             shrug=5, sole=GROUND, lift=0.075, toes=12, push=42, kick=16, toe_out=10).keyed({
    "hang_r": swinging(32, ahead=(8, 58), bend=(18, 46), out=16, wrist=16, begin=0.5), "hang_l": swinging(32, ahead=(8, 58), bend=(18, 46), out=16, wrist=16), "curl": [(0, 0.1)], "left_curl": [(0, 0.1)],
})
## It bounds, and its arms trail behind it like those of someone who has fallen into running.
BOUND = Gait(stride=2.30, stance=0.30, reach=0.30, width=0.120, height=0.680, bounce=0.045, lowest=0.14, sway=0.022, forward=0.08, twist=17, turn=16, drop=8, bend=6, hips_lean=-26, lean=-56, head=12, nod=6, follow=0.25, lag=0.04,
             shrug=6, sole=GROUND, lift=0.200, highest=0.38, toes=8, push=56, kick=36, toe_out=8).keyed({
    "hang_r": swinging(32, ahead=(-34, 62), bend=(20, 64), out=20, wrist=18, begin=0.5), "hang_l": swinging(32, ahead=(-34, 62), bend=(20, 64), out=20, wrist=18), "curl": [(0, 0.1)], "left_curl": [(0, 0.1)],
})

## Two swipes that cross, the right hand first. Each one starts behind the shoulder.
CLAW = Keyed(92, blows=[32, 54], main=[0, 10, 20, 27, 32, 38, 46, 54, 60, 74, 92], keys={
    "hips": [(0, REST), (18, (0.04, 0.690, 0.110)), (32, (0.0, 0.660, -0.120), HIT), (42, (-0.03, 0.650, -0.130)), (54, (0.0, 0.640, -0.220), HIT), (66, (0.02, 0.650, -0.210)), (92, REST)],
    "pelvis": [(0, REST), (18, (-16, -40, 0)), (32, (-24, 16, 0), HIT), (43, (-22, 34, 0)), (54, (-26, -14, 0), HIT), (66, (-24, -26, 0)), (92, REST)],
    "chest": [(0, REST), (20, (-28, -62, 10)), (32, (-52, 20, -6), HIT), (44, (-34, 54, -10)), (54, (-56, -22, 6), HIT), (66, (-54, -46, 8)), (92, REST)],
    "head": [(0, REST), (20, (4, -10, 0)), (32, (4, 4, 0)), (44, (6, 10, 0)), (54, (6, -4, 0)), (92, REST)],
    "hand": [(0, REST), (12, (0.640, 0.980, -0.080)), (21, (0.560, 1.320, 0.160)), (27, (0.630, 1.150, -0.520)), (32, (0.130, 0.840, -0.800), HIT), (37, (-0.160, 0.580, -0.860)), (44, (-0.060, 0.460, -0.800)), (54, (0.420, 0.480, -0.520)), (62, (0.520, 0.560, -0.260)), (78, (0.460, 0.600, -0.360)), (92, REST)],
    "aim": [(0, REST), (12, (0.50, 0.80, -0.30)), (21, (0.45, 0.85, 0.25)), (27, (0.25, 0.75, -0.60)), (32, (-0.15, 0.20, -0.97)), (44, (-0.30, -0.20, -0.93)), (56, (0.30, 0.0, -0.95)), (92, REST)], "flat": [(0, REST), (92, REST)], "elbow_r": [(0, REST), (21, (0.80, 0.10, 0.45)), (32, (0.90, 0.20, 0.20)), (44, (0.92, 0.25, 0.20)), (60, (0.90, 0.20, 0.40)), (92, REST)],
    "left": [(0, REST), (22, (-0.440, 0.720, -0.360)), (34, (-0.660, 0.920, 0.020)), (44, (-0.540, 1.320, 0.140)), (49, (-0.620, 1.130, -0.560)), (54, (-0.120, 0.800, -0.880), HIT), (59, (0.140, 0.520, -0.940)), (67, (0.040, 0.420, -0.880)), (80, (-0.340, 0.520, -0.680)), (92, REST)],
    "left_aim": [(0, REST), (33, (-0.95, 0.20, -0.25)), (44, (-0.45, 0.85, 0.25)), (49, (-0.25, 0.75, -0.60)), (54, (0.15, 0.20, -0.97)), (67, (0.30, -0.20, -0.93)), (92, REST)], "left_flat": [(0, REST), (92, REST)], "elbow_l": [(0, REST), (22, (-0.55, -0.45, 0.70)), (32, (-0.15, -0.90, 0.40)), (45, (-0.35, -0.90, 0.25)), (54, (-0.92, 0.15, 0.20)), (68, (-0.92, 0.25, 0.20)), (92, REST)],
    **{part: [(0, 0.2), (18, -0.4), (62, -0.4), (92, 0.2)] for part in ("curl", "left_curl")},
    "ball_l": [(0, REST), (22, REST), (27, (-0.190, 0.090, -0.340)), (31, (-0.180, GROUND, -0.460), HIT), (70, (-0.180, GROUND, -0.460)), (78, (-0.190, 0.070, -0.340)), (86, REST)], "sole_l": [(0, REST), (27, (12, 8, 0)), (31, (0, 8, 0)), (70, (0, 8, 0)), (86, REST)],
    "ball_r": [(0, REST), (42, REST), (48, (0.190, 0.080, -0.060)), (53, (0.180, GROUND, -0.180), HIT), (74, (0.180, GROUND, -0.180)), (82, (0.200, 0.080, 0.060)), (90, REST)], "sole_r": [(0, REST), (34, (-40, -20, 0)), (48, (-20, -14, 0)), (53, (0, -12, 0)), (74, (0, -12, 0)), (82, (-26, -18, 0)), (90, REST)],
})

## It drops to the ground, leaps with its arms wide, and comes down with both hands on whoever stood there.
POUNCE = Keyed(118, blows=[64], main=[0, 12, 28, 42, 47, 53, 59, 64, 70, 84, 100, 118], keys={
    "hips": [(0, REST), (18, (0.0, 0.500, 0.160)), (40, (0.0, 0.440, 0.180)), (47, (0.0, 0.760, 0.0)), (54, (0.0, 1.060, -0.060)), (59, (0.0, 0.940, -0.080)), (64, (0.0, 0.560, -0.060), HIT), (70, (0.0, 0.480, -0.050)), (86, (0.0, 0.510, -0.030)), (118, REST)],
    "pelvis": [(0, REST), (18, (-30, 0, 0)), (40, (-34, 0, 0)), (53, (-10, 0, 0)), (64, (-36, 0, 0), HIT), (86, (-36, 0, 0)), (118, REST)],
    "chest": [(0, REST), (18, (-62, 0, 0)), (40, (-68, 0, 0)), (53, (-14, 0, 0)), (64, (-66, 0, 0), HIT), (70, (-76, 0, 0)), (86, (-72, 0, 0)), (118, REST)],
    "head": [(0, REST), (40, (6, 0, 0)), (53, (4, 0, 0)), (64, (6, 0, 0)), (118, REST)],
    **{part: [(0, REST), (18, (side * 0.420, 0.300, -0.340)), (40, (side * 0.460, 0.260, -0.100)), (47, (side * 0.640, 1.000, -0.160)), (54, (side * 0.560, 1.780, -0.220)), (59, (side * 0.440, 1.500, -0.660)), (64, (side * 0.260, 0.520, -0.860), HIT), (70, (side * 0.280, 0.220, -0.700)), (88, (side * 0.320, 0.240, -0.640)), (118, REST)] for part, side in (("hand", 1), ("left", -1))},
    **{part: [(0, REST), (18, (side * 0.10, -0.55, -0.83)), (40, (side * 0.15, -0.70, -0.70)), (47, (side * 0.40, -0.10, -0.90)), (54, (side * 0.20, 0.80, -0.55)), (64, (-side * 0.10, 0.0, -1.0)), (72, (-side * 0.05, -0.25, -0.97)), (90, (0.0, -0.25, -0.97)), (118, REST)] for part, side in (("aim", 1), ("left_aim", -1))},
    **{part: [(0, REST), (118, REST)] for part in ("flat", "left_flat")}, **{part: [(0, REST), (40, (side * 0.85, 0.40, 0.30)), (54, (side * 0.90, 0.10, 0.10)), (64, (side * 0.90, 0.30, 0.20)), (88, (side * 0.85, 0.45, 0.25)), (118, REST)] for part, side in (("elbow_r", 1), ("elbow_l", -1))},
    **{part: [(0, 0.2), (44, 0.0), (54, -0.4), (72, -0.4), (118, 0.2)] for part in ("curl", "left_curl")},
    "ball_l": [(0, REST), (42, REST), (48, (-0.180, 0.200, 0.140)), (55, (-0.180, 0.560, 0.180)), (60, (-0.190, 0.320, -0.080)), (64, (-0.200, GROUND, -0.200), HIT), (96, (-0.200, GROUND, -0.200)), (104, (-0.200, 0.060, -0.220)), (112, REST)], "sole_l": [(0, REST), (42, REST), (48, (-60, 8, 0)), (56, (-50, 8, 0)), (64, (0, 10, 0)), (112, REST)],
    "ball_r": [(0, REST), (8, REST), (14, (0.215, 0.050, 0.180)), (20, (0.215, GROUND, 0.140)), (42, (0.215, GROUND, 0.140)), (48, (0.180, 0.160, 0.260)), (55, (0.180, 0.460, 0.340)), (60, (0.200, 0.300, 0.160)), (64, (0.215, GROUND, 0.060), HIT), (92, (0.215, GROUND, 0.060)), (100, (0.215, 0.070, 0.150)), (110, REST)], "sole_r": [(0, REST), (20, (-10, -20, 0)), (42, (-14, -20, 0)), (48, (-70, -12, 0)), (56, (-60, -10, 0)), (64, (-14, -18, 0)), (92, (-14, -18, 0)), (110, REST)],
})


def _sides(value):
    x, y, z = value
    return value, (-x, y, z)


## The cage keeps it off the ground: it sinks to its knees and tips over onto the bars in front.
(FIST, LEFT_FIST), (FAR, LEFT_FAR) = _sides((0.560, 0.330, -0.360)), _sides((0.600, 0.120, -0.560))
CAGED = Bearing(hips=0.80, droops=((0.480, 0.790, -0.140), (0.0, -1.0, 0.0)), idle=((-0.480, 0.790, -0.080), (0.0, -1.0, 0.0)), falling={
    "hips": [(0, REST), (9, (0.02, 0.750, 0.060)), (20, (0.01, 0.560, 0.050)), (28, (0.0, 0.420, 0.040), HIT), (34, (0.0, 0.440, 0.030)), (54, (0.0, 0.440, 0.0)), (66, (0.0, 0.400, -0.060)), (76, (0.0, 0.360, -0.160), HIT), (110, (0.0, 0.360, -0.160))],
    "pelvis": [(0, REST), (9, (8, -14, 0)), (28, (-4, 0, 0)), (54, (-8, 0, 0)), (66, (-40, 0, 0)), (76, (-72, 0, 0), HIT), (110, (-72, 0, 0))],
    "chest": [(0, REST), (9, (14, -16, 6)), (28, (-18, 0, 0), HIT), (54, (-20, 0, 0)), (66, (-48, 0, 0)), (76, (-78, 0, 0), HIT), (81, (-74, 0, 0)), (87, (-78, 0, 0)), (110, (-78, 0, 0))],
    "head": [(0, REST), (30, (-24, 0, 0)), (56, (-10, 0, 0)), (76, (-24, 0, 0)), (110, (-26, 0, 0))],
    "hand": [(0, REST), (28, (0.500, 0.600, -0.160), HIT), (54, (0.500, 0.600, -0.180)), (66, FIST), (76, FAR, HIT), (110, FAR)], "aim": [(0, REST), (54, (0.0, -1.0, 0.0)), (76, (0.35, -0.10, -0.92)), (110, (0.35, -0.10, -0.92))], "flat": [(0, REST), (54, REST), (76, (0.0, 1.0, 0.0)), (110, (0.0, 1.0, 0.0))],
    "left": [(0, REST), (28, (-0.500, 0.600, -0.160), HIT), (54, (-0.500, 0.600, -0.180)), (66, LEFT_FIST), (76, LEFT_FAR, HIT), (110, LEFT_FAR)], "left_aim": [(0, REST), (54, (0.0, -1.0, 0.0)), (76, (-0.35, -0.10, -0.92)), (110, (-0.35, -0.10, -0.92))], "left_flat": [(0, REST), (54, REST), (76, (0.0, 1.0, 0.0)), (110, (0.0, 1.0, 0.0))],
    "left_curl": [(0, 1.0)], "elbow_r": [(0, REST), (110, (0.90, 0.40, 0.20))], "elbow_l": [(0, REST), (110, (-0.90, 0.40, 0.20))],
})
## Without the cage it lies flat, one hand reached out.
FREE = Bearing(hips=0.80, droops=((0.420, 0.560, -0.180), (0.0, -0.20, -0.95)), idle=((-0.420, 0.560, -0.160), (0.0, -0.20, -0.95)), lies=((-0.360, 0.070, -0.900), (0.15, 0.0, -0.98)))


def _wide(moves):
    """The moves that it shares with the Heirs, for its hips."""
    fall, *drifts = moves["fall"]
    return {"fall": [spread(fall, WIDE), *drifts], "dazed": spread(moves["dazed"], WIDE), "defeat": spread(moves["defeat"], WIDE)}


def _bare(moves):
    fall, *drifts = moves["fall"]
    return moves | {"fall": [bared(BARE_POSE, fall), *drifts], "dazed": bared(BARE_POSE, moves["dazed"]), "defeat": bared(BARE_POSE, moves["defeat"])}


MOVES = {
    "ready": [READY, breathing(deep=0.8)], "walk": WALK, "run": RUN, "climb": stepping_up(), **_wide(shared(CAGED)), "swing": SWING, "slam": SLAM, "break_out": BREAK_OUT,
    **titled({"ready": [BARE_POSE, breathing(200, 1.5)], "climb": bared(BARE_POSE, stepping_up()), "walk": bared(BARE_POSE, PROWL), "run": bared(BARE_POSE, BOUND), **_bare(_wide(shared(FREE)))}),
    "claw": bared(BARE_POSE, CLAW), "pounce": bared(BARE_POSE, POUNCE),
}
