"""One bone of its back, half in the ground and low enough to step over. The spine runs along Z."""
from statue_plan import Statue
from volumes import Ball, Joined, Slab, Tube, both

OLD = 0
_WINGS = both(Tube([(0.5, 0.0, 0.0), (1.4, 0.02, 0.12), (2.15, -0.12, 0.30)], [0.34, 0.24, 0.30], OLD, 0.1, flat=0.62, up=(0, 1, 0)))
_WINGS.melt = 0.30
_RIMS = [Ball((0, -0.10, z), (0.80, 0.40, 0.20), OLD, 0.16) for z in (-0.56, 0.56)]
STATUE = Statue(Joined(Ball((0, -0.12, 0), (0.66, 0.34, 0.75), OLD), *_RIMS, _WINGS, Tube([(0, 0.0, -0.35), (0, 0.20, 0.05), (0, 0.14, 0.55)], [0.12, 0.15, 0.08], OLD, 0.2)), cell=0.055, triangles=420, reach=0.3)
