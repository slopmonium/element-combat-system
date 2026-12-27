"""How the Doorward moves. Behind its door it only shuffles: the door goes first, and the rest hides and peeps out. Once
that is broken it runs, and does not stop for anybody. The door is strapped to the forearm: see oma_moves.py."""
from dataclasses import replace

from characters.heir_moves import Bearing, shared
from characters.shedding import bared, stepping_up, titled
from kit.moves.gait import Gait
from kit.moves.hanging import swinging
from kit.moves.loops import breathing
from kit.moves.pace import joined, rounds
from kit.moves.pendulum import pendulum
from kit.moves.poses import HIT, REST, Altered, Keyed

GROUND = 0.03
ASIDE = [(0, (-0.70, 0.0, 0.70))]

## All of it is behind the door, and the key stands beside it like the halberd of a guard.
READY = Altered({
    "hips": [(0, (0.0, 0.985, 0.03))], "pelvis": [(0, (-4, -22, 0))], "chest": [(0, (-8, -24, 0))], "head": [(0, (-2, 0, 0))],
    "ball_l": [(0, (-0.17, GROUND, -0.20))], "sole_l": [(0, (0, 10, 0))], "ball_r": [(0, (0.20, GROUND, 0.17))], "sole_r": [(0, (0, -46, 0))],
    "hold": [(0, 0)], "hand": [(0, (0.440, 1.060, -0.040))], "aim": [(0, (0.10, 0.98, -0.16))], "flat": [(0, (0.0, 0.16, 0.98))], "elbow_r": [(0, (0.80, -0.30, 0.55))],
    "left": [(0, (0.045, 1.070, -0.440))], "left_aim": [(0, (0.0, 1.0, 0.03))], "left_flat": ASIDE, "elbow_l": [(0, (-0.90, -0.10, -0.42))], "left_curl": [(0, 1.0)],
})


def _behind(last, up, late):
    """The door rises and sinks with each step, a little after the hips. It never opens."""
    door = pendulum(last // 2, behind=(0.045, 1.065, -0.440), low=(0.040, 1.065 + up / 2, -0.445), ahead=(0.035, 1.065 + up, -0.450), late=late)
    key = pendulum(last // 2, behind=(0.440, 1.060, -0.050), low=(0.440, 1.065, -0.070), ahead=(0.440, 1.075, -0.090), late=late)
    twice = lambda keys: keys + [(frame + last // 2, value) for frame, value in keys]
    return {"left": twice(door), "hand": twice(key), "hold": [(0, 0)], "left_aim": [(0, (0.0, 1.0, 0.03))], "left_flat": ASIDE, "elbow_l": [(0, (-0.90, -0.10, -0.42))], "left_curl": [(0, 1.0)],
            "aim": [(0, (0.10, 0.98, -0.16))], "flat": [(0, (0.0, 0.16, 0.98))], "elbow_r": [(0, (0.80, -0.30, 0.55))]}


## Short steps with bent knees, turned aside, as one goes past a dog.
WALK = Gait(stride=0.92, stance=0.62, reach=0.26, width=0.110, height=0.960, bounce=0.012, sway=0.022, twist=5, turn=3, drop=4, bend=3, aside=-22, hips_lean=-4, lean=-8, head=-2, nod=1.5, follow=0.0, lag=0.04,
            sole=GROUND, lift=0.055, toes=12, push=30, kick=10, toe_out=12).keyed(_behind(32, 0.024, 2))
RUN = Gait(stride=1.60, stance=0.46, reach=0.33, width=0.100, height=0.925, bounce=0.022, lowest=0.10, sway=0.024, twist=7, turn=4, drop=5, bend=4, aside=-20, hips_lean=-6, lean=-14, head=0, nod=2.5, follow=0.0, lag=0.04,
           sole=GROUND, lift=0.120, toes=10, push=42, kick=20, toe_out=10).keyed(_behind(32, 0.040, 2))

## It ducks, and then the whole door comes at whoever knocked.
DRAWN = (-0.16, GROUND, 0.030)
PUSHED = {"left": (-0.040, 1.080, -0.730), "elbow_l": (-0.92, -0.10, -0.10), "hips": (0.0, 0.860, -0.250)}
BASH = Keyed(106, blows=[50], left_blows=True, main=[0, 14, 28, 42, 46, 50, 55, 70, 86, 106], keys={
    "hips": [(0, REST), (18, (0.02, 0.880, 0.130)), (40, (0.02, 0.850, 0.160)), (47, PUSHED["hips"], HIT), (56, (0.0, 0.835, -0.270)), (70, (0.0, 0.850, -0.250)), (106, REST)],
    "pelvis": [(0, REST), (18, (-6, -34, 0)), (40, (-6, -40, 0)), (47, (-12, -14, 0), HIT), (70, (-12, -14, 0)), (106, REST)],
    "chest": [(0, REST), (20, (-14, -44, 0)), (41, (-16, -52, 0)), (47, (-26, -18, 0), HIT), (56, (-30, -14, 0)), (70, (-27, -16, 0)), (106, REST)],
    "head": [(0, REST), (22, (-8, 0, 0)), (50, (8, 0, 0)), (70, (6, 0, 0)), (106, REST)],
    "left": [(0, REST), (20, (0.050, 1.030, -0.400)), (41, (0.055, 1.020, -0.380)), (46, (0.030, 1.040, -0.520)), (50, PUSHED["left"], HIT), (55, (-0.040, 1.070, -0.740)), (70, (-0.030, 1.060, -0.700)), (106, REST)],
    "left_aim": [(0, REST), (41, (0.0, 0.99, -0.10)), (50, (0.0, 1.0, 0.10)), (70, (0.0, 1.0, 0.08)), (106, REST)], "left_flat": ASIDE, "elbow_l": [(0, REST), (41, (-0.90, -0.05, -0.42)), (50, PUSHED["elbow_l"]), (70, PUSHED["elbow_l"]), (106, REST)],
    "hand": [(0, REST), (22, (0.450, 1.000, 0.060)), (41, (0.450, 0.980, 0.080)), (50, (0.470, 0.970, -0.080), HIT), (70, (0.470, 0.975, -0.080)), (106, REST)], "aim": [(0, REST), (41, (0.12, 0.98, 0.08)), (52, (0.18, 0.96, -0.24)), (70, (0.16, 0.97, -0.20)), (106, REST)],
    "ball_l": [(0, REST), (6, REST), (12, (-0.16, 0.050, -0.060)), (18, DRAWN), (39, DRAWN), (45, (-0.16, 0.090, -0.200)), (50, (-0.15, GROUND, -0.480), HIT), (76, (-0.15, GROUND, -0.480)), (86, (-0.16, 0.060, -0.340)), (96, REST)], "sole_l": [(0, REST), (18, (0, 14, 0)), (39, (0, 14, 0)), (45, (4, 6, 0)), (50, (0, 8, 0)), (76, (0, 8, 0)), (96, REST)],
    "ball_r": [(0, REST), (16, REST), (22, (0.21, 0.050, 0.260)), (28, (0.21, GROUND, 0.340)), (76, (0.21, GROUND, 0.340)), (84, (0.20, 0.050, 0.240)), (92, REST)], "sole_r": [(0, REST), (40, (0, -56, 0)), (52, (-36, -20, 0)), (76, (-34, -22, 0)), (92, REST)],
})

## The door sinks, and the key looks over the roof of it, up high, and comes down.
OVER = ((0.390, 1.700, -0.520), (-0.12, -0.34, -0.93))
STAB = Keyed(112, blows=[56], main=[0, 14, 28, 46, 51, 56, 62, 76, 92, 112], keys={
    "hips": [(0, REST), (20, (0.01, 0.990, 0.060)), (46, (0.01, 1.030, 0.060)), (56, (0.0, 0.990, -0.140), HIT), (62, (0.0, 0.970, -0.150)), (76, (0.0, 0.975, -0.140)), (112, REST)],
    "pelvis": [(0, REST), (22, (0, -38, 0)), (46, (2, -46, 0)), (56, (-8, 4, 0), HIT), (76, (-8, 4, 0)), (112, REST)],
    "chest": [(0, REST), (24, (2, -52, -6)), (47, (5, -64, -8)), (56, (-18, 10, 0), HIT), (62, (-22, 16, 2)), (76, (-20, 12, 0)), (112, REST)],
    "head": [(0, REST), (24, (6, 0, 0)), (47, (6, 0, 0)), (56, (6, 0, 0)), (76, (4, 0, 0)), (112, REST)],
    "hand": [(0, REST), (14, (0.500, 1.300, 0.060)), (28, (0.440, 1.640, 0.200)), (47, (0.430, 1.720, 0.270)), (56, OVER[0], HIT), (62, (0.390, 1.680, -0.530)), (74, (0.390, 1.700, -0.480)), (88, (0.500, 1.520, -0.120)), (100, (0.480, 1.180, 0.0)), (112, REST)],
    "aim": [(0, REST), (14, (0.05, 0.88, -0.48)), (28, (-0.05, 0.10, -0.99)), (47, (-0.10, -0.14, -0.98)), (56, OVER[1]), (74, OVER[1]), (88, (0.10, 0.45, -0.88)), (100, (0.12, 0.90, -0.40)), (112, REST)],
    "flat": [(0, REST), (28, (0.0, 0.99, 0.10)), (74, (0.0, 0.93, -0.36)), (100, (0.0, 0.45, 0.90)), (112, REST)], "elbow_r": [(0, REST), (28, (0.85, -0.45, 0.25)), (47, (0.85, -0.45, 0.25)), (56, (0.85, -0.50, 0.0)), (76, (0.85, -0.50, 0.0)), (100, (0.85, -0.30, 0.45)), (112, REST)],
    "left": [(0, REST), (28, (0.040, 1.080, -0.440)), (47, (0.040, 1.090, -0.440)), (56, (-0.070, 1.030, -0.470), HIT), (76, (-0.065, 1.035, -0.465)), (112, REST)], "left_aim": [(0, REST), (112, REST)], "left_flat": ASIDE,
    "elbow_l": [(0, REST), (47, (-0.90, -0.10, -0.42)), (56, (-0.98, -0.10, -0.05)), (76, (-0.98, -0.10, -0.05)), (112, REST)],
    "ball_l": [(0, REST), (40, REST), (47, (-0.17, 0.070, -0.280)), (54, (-0.16, GROUND, -0.400), HIT), (82, (-0.16, GROUND, -0.400)), (90, (-0.17, 0.055, -0.290)), (100, REST)], "sole_l": [(0, REST), (47, (10, 8, 0)), (54, (0, 8, 0)), (100, REST)],
    "ball_r": [(0, REST), (54, REST), (60, (0.20, GROUND, 0.200)), (82, (0.20, GROUND, 0.200)), (98, REST)], "sole_r": [(0, REST), (47, (0, -58, 0)), (58, (-34, -24, 0)), (82, (-34, -24, 0)), (98, REST)],
})


## About to run: far ahead of its feet, the key trailing behind.
READY_BARE = Keyed(1, loop=True, keys={
    "hips": [(0, (0.0, 0.840, 0.10))], "pelvis": [(0, (-26, -10, 0))], "chest": [(0, (-48, -18, 0))], "head": [(0, (-10, 4, 0))],
    "ball_l": [(0, (-0.13, GROUND, -0.30))], "sole_l": [(0, (0, 6, 0))], "ball_r": [(0, (0.14, GROUND, 0.46))], "sole_r": [(0, (-34, -10, 0))],
    "hold": [(0, 0)], "hand": [(0, (0.490, 0.930, 0.090))], "aim": [(0, (0.30, 0.10, 0.95))], "flat": [(0, (0.95, 0.0, -0.30))], "elbow_r": [(0, (0.55, 0.40, 0.75))],
    "left": [(0, (-0.300, 0.880, -0.500))], "left_aim": [(0, (0.3, 0.6, -0.70))], "left_flat": ASIDE, "elbow_l": [(0, (-0.85, 0.05, 0.50))], "left_curl": [(0, 0.8)],
})
HELD = {part: keys[0][1] for part, keys in READY_BARE.keys.items()} ## how it stands once it is out
TRAILING = {part: READY_BARE.keys[part] for part in ("hold", "aim", "flat", "elbow_r", "left_curl")}

## It puts its shoulder to its own door, and kicks it off.
FREED = 42
BREAK_OUT = Keyed(92, blows=[FREED], left_blows=True, main=[0, 10, 22, 34, 38, FREED, 48, 60, 74, 92], keys={
    "hips": [(0, REST), (14, (0.02, 0.900, 0.110)), (33, (0.02, 0.880, 0.130)), (FREED, (0.0, 1.000, -0.020), HIT), (52, (0.0, 0.980, 0.0)), (92, HELD["hips"])],
    "pelvis": [(0, REST), (14, (-8, -36, 0)), (33, (-10, -40, 0)), (FREED, (4, 8, 0), HIT), (54, (2, 6, 0)), (92, HELD["pelvis"])],
    "chest": [(0, REST), (16, (-30, -46, 0)), (34, (-34, -52, 0)), (FREED, (16, 26, 0), HIT), (50, (18, 28, 0)), (62, (6, 10, 0)), (92, HELD["chest"])],
    "head": [(0, REST), (16, (-22, 0, 0)), (34, (-24, 0, 0)), (FREED + 2, (18, 0, 0)), (54, (18, 0, 0)), (92, HELD["head"])],
    "left": [(0, REST), (16, (0.050, 1.010, -0.400)), (34, (0.055, 1.000, -0.390)), (FREED, (-0.440, 1.240, -0.400), HIT), (50, (-0.560, 1.220, -0.120)), (62, (-0.500, 1.040, -0.160)), (92, HELD["left"])], "left_aim": [(0, REST), (34, (0.0, 1.0, -0.05)), (92, HELD["left_aim"])], "left_flat": ASIDE,
    "elbow_l": [(0, REST), (34, (-0.90, -0.05, -0.42)), (FREED, (-0.60, -0.70, 0.35)), (62, (-0.60, -0.60, 0.50)), (92, HELD["elbow_l"])], "left_curl": [(0, 1.0), (FREED, 1.0), (48, 0.0), (92, 0.8)],
    "hand": [(0, REST), (16, (0.460, 0.980, 0.040)), (34, (0.460, 0.960, 0.050)), (FREED, (0.560, 1.300, 0.0), HIT), (52, (0.580, 1.300, 0.080)), (92, HELD["hand"])],
    "aim": [(0, REST), (34, (0.14, 0.98, -0.10)), (FREED, (0.50, 0.86, 0.10)), (54, (0.60, 0.74, 0.30)), (72, (0.62, 0.40, 0.68)), (92, HELD["aim"])], "flat": [(0, REST), (54, (0.10, 0.30, -0.95)), (92, HELD["flat"])], "elbow_r": [(0, REST), (FREED, (0.55, -0.75, 0.35)), (60, (0.60, -0.50, 0.60)), (92, HELD["elbow_r"])],
    "ball_l": [(0, REST), (4, REST), (9, (-0.16, 0.050, -0.060)), (14, DRAWN), (66, DRAWN), (74, (-0.15, 0.080, -0.260)), (82, HELD["ball_l"])], "sole_l": [(0, REST), (82, HELD["sole_l"])],
    "ball_r": [(0, REST), (52, REST), (62, (0.17, 0.080, 0.330)), (72, HELD["ball_r"])], "sole_r": [(0, REST), (52, REST), (72, HELD["sole_r"])],
})

## Quick even when it only walks, the head low like a runner who looks for a gap.
PROWL = Gait(stride=1.50, stance=0.54, reach=0.37, width=0.060, height=0.900, bounce=0.022, sway=0.020, forward=0.06, twist=10, turn=11, drop=5, bend=4, hips_lean=-18, lean=-34, head=2, nod=2.5, follow=0.2, lag=0.05,
             shrug=4, sole=GROUND, lift=0.080, toes=14, push=48, kick=20, toe_out=4).keyed(TRAILING | {
    "hand": pendulum(32, behind=(0.490, 0.960, 0.200), low=(0.490, 0.930, 0.130), ahead=(0.475, 0.940, 0.040), begin=0.5), "hang_l": swinging(32, ahead=(-48, 22), bend=(24, 58), out=18, wrist=0)})
## Its feet hardly touch the ground, and the key trails behind it like a tail.
SPRINT = Gait(stride=3.70, stance=0.22, reach=0.32, width=0.050, height=0.850, bounce=0.040, lowest=0.14, sway=0.014, forward=0.06, twist=16, turn=15, drop=7, bend=5, hips_lean=-26, lean=-50, head=12, nod=4, follow=0.2, lag=0.04,
              shrug=6, sole=GROUND, lift=0.300, highest=0.38, toes=6, push=60, kick=44, toe_out=3).keyed(TRAILING | {
    "hand": pendulum(32, behind=(0.470, 0.960, 0.220), low=(0.480, 0.930, 0.150), ahead=(0.470, 0.930, 0.060), begin=0.5), "hang_l": swinging(32, ahead=(-78, 26), bend=(54, 96), out=22, wrist=0)})

## Down like a sprinter with the key drawn back, off, a thrust to the side in passing, and it slides to a halt.
STARTS, STRIDE = 42, 20
STABBED = STARTS + 22
DASHING = Gait(stride=4.2, last=STRIDE, stance=0.20, reach=0.34, width=0.050, height=0.800, bounce=0.034, lowest=0.14, sway=0.010, forward=0.04, twist=16, turn=6, drop=6, bend=2, hips_lean=-30, lean=-58, head=16, nod=2, follow=0.1,
               sole=GROUND, lift=0.300, highest=0.38, toes=6, push=60, kick=40, toe_out=3).keyed({})
LEGS = ("ball_l", "sole_l", "ball_r", "sole_r")
RUNS = {part: [key for key in keys if STARTS < key[0] < STARTS + STRIDE * 1.4] for part, keys in rounds(DASHING, STARTS, 2).items() if part in LEGS}
STOPPED = STARTS + round(STRIDE * 1.4)
LEVEL = (0.02, -0.02, -1.0)
DASH = Keyed(112, blows=[STARTS], main=[0, 14, 30, STARTS, 47, 52, 57, STABBED, 70, 82, 96, 112], keys=joined({
    "ball_l": [(0, REST), (STARTS, REST)], "sole_l": [(0, REST), (STARTS, REST)],
    "ball_r": [(0, REST), (30, REST), (STARTS - 2, (0.13, GROUND, 0.480))], "sole_r": [(0, REST), (30, (-48, -8, 0)), (STARTS - 2, (-56, -6, 0))],
}, RUNS, {
    "ball_l": [(STOPPED + 4, (-0.14, GROUND, -0.560), HIT), (96, (-0.14, GROUND, -0.480)), (103, (-0.14, 0.060, -0.380)), (110, REST)], "sole_l": [(STOPPED + 4, (10, 20, 0)), (92, (0, 20, 0)), (110, REST)],
    "ball_r": [(STOPPED + 5, (0.15, GROUND, 0.420), HIT), (112, REST)], "sole_r": [(STOPPED + 5, (-30, -30, 0)), (112, REST)],
}) | {
    "hips": [(0, REST), (18, (0.02, 0.720, 0.130)), (36, (0.02, 0.660, 0.140)), (STARTS + 5, (0.0, 0.790, -0.060)), (STABBED, (0.0, 0.780, -0.060), HIT), (76, (0.0, 0.640, 0.140)), (90, (0.0, 0.660, 0.140)), (112, REST)],
    "pelvis": [(0, REST), (20, (-36, -22, 0)), (38, (-40, -28, 0)), (STARTS + 8, (-32, -6, 0)), (STABBED, (-30, 6, 0), HIT), (76, (-10, 20, 0)), (90, (-12, 16, 0)), (112, REST)],
    "chest": [(0, REST), (20, (-66, -34, 0)), (38, (-70, -42, 0)), (STARTS + 8, (-58, -20, 0)), (STABBED, (-52, 26, 0), HIT), (76, (-24, 38, 6)), (90, (-28, 30, 4)), (112, REST)],
    "head": [(0, REST), (38, (8, 0, 0)), (STARTS + 8, (14, 0, 0)), (76, (0, 6, 0)), (112, REST)],
    "hand": [(0, REST), (10, (0.540, 1.000, 0.040)), (22, (0.460, 0.840, 0.260)), (38, (0.450, 0.820, 0.310)), (STARTS + 8, (0.460, 0.900, 0.120)), (STARTS + 15, (0.460, 0.930, 0.060)), (STABBED, (0.380, 0.960, -0.640), HIT), (72, (0.440, 0.980, -0.500)), (86, (0.560, 1.060, -0.200)), (112, REST)],
    "aim": [(0, REST), (6, (0.35, 0.60, 0.70)), (11, (0.25, 0.97, 0.0)), (17, (0.10, 0.60, -0.80)), (24, LEVEL), (STABBED, LEVEL), (74, (0.05, 0.10, -0.99)), (84, (0.20, 0.70, -0.68)), (92, (0.30, 0.95, 0.0)), (100, (0.35, 0.65, 0.68)), (112, REST)],
    "flat": [(0, REST), (112, REST)], "elbow_r": [(0, REST), (20, (0.70, 0.30, 0.65)), (STARTS + 15, (0.70, 0.30, 0.65)), (STABBED, (0.90, 0.30, 0.30)), (84, (0.75, 0.20, 0.60)), (112, REST)],
    "left": [(0, REST), (20, (-0.220, 0.420, -0.560)), (38, (-0.200, 0.340, -0.560)), (STARTS + 8, (-0.380, 0.900, -0.420)), (STABBED, (-0.430, 0.960, 0.040), HIT), (80, (-0.500, 1.000, -0.160)), (112, REST)], "left_aim": [(0, REST), (112, REST)], "elbow_l": [(0, REST), (38, (-0.90, 0.20, 0.35)), (STABBED, (-0.90, 0.0, 0.40)), (112, REST)], "left_curl": [(0, 0.8), (38, 0.2), (STABBED, 0.8), (112, 0.8)],
})

## Two short thrusts, for whoever stands in the way.
PRICK = Keyed(88, blows=[32, 52], main=[0, 10, 22, 28, 32, 40, 47, 52, 58, 72, 88], keys={
    "hips": [(0, REST), (22, (0.02, 0.830, 0.110)), (32, (0.0, 0.800, -0.140), HIT), (42, (0.0, 0.830, -0.080)), (52, (0.0, 0.780, -0.220), HIT), (62, (0.0, 0.790, -0.210)), (88, REST)],
    "pelvis": [(0, REST), (22, (-18, -40, 0)), (32, (-22, 0, 0), HIT), (43, (-20, -24, 0)), (52, (-24, 6, 0), HIT), (62, (-22, 6, 0)), (88, REST)],
    "chest": [(0, REST), (23, (-28, -58, 0)), (32, (-42, 6, 0), HIT), (43, (-34, -36, 0)), (52, (-46, 16, 0), HIT), (62, (-44, 14, 0)), (88, REST)],
    "head": [(0, REST), (23, (2, 0, 0)), (52, (4, 0, 0)), (88, REST)],
    "hand": [(0, REST), (10, (0.560, 1.060, 0.040)), (23, (0.440, 1.020, 0.220)), (32, (0.340, 1.080, -0.560), HIT), (43, (0.430, 1.020, 0.0)), (52, (0.320, 0.980, -0.700), HIT), (62, (0.340, 0.990, -0.640)), (74, (0.520, 1.040, -0.200)), (88, REST)],
    "aim": [(0, REST), (5, (0.35, 0.60, 0.70)), (10, (0.25, 0.97, 0.0)), (15, (0.10, 0.60, -0.80)), (22, (0.0, -0.04, -1.0)), (62, (0.0, -0.06, -1.0)), (69, (0.15, 0.70, -0.70)), (75, (0.30, 0.95, 0.0)), (81, (0.35, 0.65, 0.68)), (88, REST)], "flat": [(0, REST), (88, REST)],
    "elbow_r": [(0, REST), (23, (0.80, 0.25, 0.55)), (32, (0.90, 0.10, 0.40)), (52, (0.90, 0.10, 0.40)), (74, (0.80, 0.10, 0.60)), (88, REST)],
    "left": [(0, REST), (23, (-0.160, 1.020, -0.560)), (32, (-0.420, 0.980, -0.060)), (43, (-0.340, 1.000, -0.300)), (52, (-0.430, 0.980, 0.0)), (66, (-0.420, 0.960, -0.120)), (88, REST)], "left_aim": [(0, REST), (88, REST)], "elbow_l": [(0, REST), (23, (-0.92, 0.0, 0.35)), (52, (-0.92, 0.0, 0.40)), (88, REST)], "left_curl": [(0, 0.8)],
    "ball_l": [(0, REST), (22, REST), (27, (-0.13, 0.080, -0.420)), (31, (-0.13, GROUND, -0.560), HIT), (68, (-0.13, GROUND, -0.560)), (76, (-0.13, 0.070, -0.420)), (84, REST)], "sole_l": [(0, REST), (27, (14, 4, 0)), (31, (0, 6, 0)), (84, REST)],
    "ball_r": [(0, REST), (44, REST), (50, (0.14, GROUND, 0.360)), (70, (0.14, GROUND, 0.360)), (84, REST)], "sole_r": [(0, REST), (22, (-20, -30, 0)), (33, (-50, -10, 0)), (70, (-50, -10, 0)), (84, REST)],
})

## It sinks to its knees behind the door, and lies down on it.
KNEELS, FLAT = (0.045, 0.930, -0.460), (0.050, 0.095, -0.640)
SHUT = Bearing(hips=1.030, droops=((0.440, 1.040, -0.060), (0.16, 0.98, 0.10)), idle=((-0.120, 0.980, -0.420), (0.05, 0.99, 0.10)), falling={
    "hips": [(0, REST), (9, (0.03, 0.940, 0.090)), (20, (0.02, 0.740, 0.080)), (28, (0.01, 0.500, 0.060), HIT), (34, (0.01, 0.520, 0.060)), (56, (0.0, 0.520, 0.030)), (68, (0.0, 0.400, -0.060)), (78, (0.0, 0.290, -0.140), HIT), (110, (0.0, 0.290, -0.140))],
    "pelvis": [(0, REST), (9, (6, -22, 0)), (28, (-2, -10, 0)), (56, (-6, -4, 0)), (68, (-44, 0, 0)), (78, (-84, 0, 0), HIT), (110, (-84, 0, 0))],
    "chest": [(0, REST), (9, (8, -24, 6)), (28, (-14, -10, 0), HIT), (56, (-22, -4, 0)), (68, (-52, 0, 0)), (78, (-86, 0, 0), HIT), (82, (-82, 0, 0)), (88, (-86, 0, 0)), (110, (-86, 0, 0))],
    "left": [(0, REST), (28, KNEELS, HIT), (56, KNEELS), (68, (0.050, 0.560, -0.700)), (78, FLAT, HIT), (110, FLAT)], "left_aim": [(0, REST), (56, (0.0, 1.0, 0.0)), (68, (0.0, 0.60, -0.80)), (78, (0.0, 0.0, -1.0)), (110, (0.0, 0.0, -1.0))], "left_flat": ASIDE, "elbow_l": [(0, REST), (56, REST), (78, (-1.0, 0.10, -0.10)), (110, (-1.0, 0.10, -0.10))], "left_curl": [(0, 1.0)],
})
OPEN = Bearing(hips=1.030, droops=((0.470, 0.960, 0.0), (0.55, -0.40, -0.74)))


def _hidden(moves):
    """Even in a fall it holds the door before it."""
    fall, *drifts = moves["fall"]
    return moves | {"fall": [replace(fall, keys=fall.keys | {"left": [(0, (0.045, 1.180, -0.440))], "left_aim": [(0, (0.0, 1.0, 0.03))], "left_flat": ASIDE, "elbow_l": [(0, (-0.90, -0.10, -0.42))]}), *drifts]}


def _bare(moves):
    fall, *drifts = moves["fall"]
    return moves | {"fall": [bared(READY_BARE, fall), *drifts], "dazed": bared(READY_BARE, moves["dazed"]), "defeat": bared(READY_BARE, moves["defeat"])}


MOVES = {
    "ready": [READY, breathing()], "walk": WALK, "run": RUN, "climb": stepping_up(), **_hidden(shared(SHUT)), "bash": BASH, "stab": STAB, "break_out": BREAK_OUT,
    **titled({"ready": [READY_BARE, breathing(180, 1.4)], "climb": bared(READY_BARE, stepping_up()), "walk": bared(READY_BARE, PROWL), "run": bared(READY_BARE, SPRINT), **_bare(shared(OPEN))}),
    "dash": bared(READY_BARE, DASH), "prick": bared(READY_BARE, PRICK),
}
