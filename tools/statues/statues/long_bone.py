"""A bone of a leg, a metre long, lying along X on the ground."""
from statue_plan import Statue
from volumes import Ball, Joined, Tube

BONE = 0
_SHAFT = Tube([(-0.40, 0.075, 0.0), (-0.12, 0.085, 0.018), (0.16, 0.085, 0.012), (0.41, 0.075, -0.01)], [0.062, 0.043, 0.045, 0.066], BONE, 0.05)
_ENDS = [
    Ball((-0.435, 0.085, 0.060), (0.072, 0.070, 0.060), BONE, 0.05), Ball((-0.440, 0.075, -0.052), (0.066, 0.064, 0.058), BONE, 0.05),
    Ball((0.445, 0.085, 0.052), (0.066, 0.066, 0.056), BONE, 0.05), Ball((0.430, 0.105, -0.075), (0.068, 0.068, 0.068), BONE, 0.05),
]
STATUE = Statue(Joined(_SHAFT, *_ENDS), cell=0.014, triangles=150, reach=0.03)
