"""A rib of the beast, ten metres tall, on the +X side. It leans a little to the court."""
from statue_plan import Statue
from volumes import Ball, Joined, Tube

HIGH = 10.0


def bow(share):
    """Where it is after this share of its length."""
    foot, bend, tip = (3.0, -1.2, 0.0), (7.8, 5.5, 0.4), (1.6, HIGH, 0.93)
    return [(1 - share) ** 3 * a + 3 * (1 - share) ** 2 * share * (a + (b - a) * 0.67) + 3 * (1 - share) * share ** 2 * (c + (b - c) * 0.67) + share ** 3 * c for a, b, c in zip(foot, bend, tip)]


def rib(until=1.0, steps=10):
    along = [until * step / steps for step in range(steps + 1)]
    wide = [0.66 - 0.50 * share ** 1.5 for share in along]
    blade = Tube([bow(share) for share in along], wide, 0, 0.1, flat=0.62, up=(0, 0, 1), steps=2)
    # A keel along its outer side, and a swelling where it bends most.
    keel = Tube([(x + 0.30 * w, y + 0.05, z) for (x, y, z), w in zip(map(bow, along[1:-1]), wide[1:-1])], [0.36 * w for w in wide[1:-1]], 0, 0.22, steps=2)
    return Joined(blade, keel, Ball(bow(0.16), (0.72, 0.85, 0.46), 0, 0.5))


STATUE = Statue(rib(), cell=0.11, triangles=420, reach=0.4)
