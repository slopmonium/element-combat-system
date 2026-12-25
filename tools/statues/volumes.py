"""Volumes that melt into each other. Each one answers for many points at once how far they are from
its surface, less than 0 inside, and which tones it has there.

Metres, Y up, as in the game. A tone is a number: which colour that is, the game decides."""
import numpy as np

TONES = 4
FAR = 1e3


def unit(way):
    way = np.asarray(way, float)
    return way / np.linalg.norm(way, axis=-1, keepdims=True)


def curve(points, count):
    """[count] places along a smooth line through [points]. Their columns can be anything."""
    points = np.asarray(points, float)
    if len(points) < 3:
        return points[0] + (points[-1] - points[0]) * np.linspace(0, 1, count)[:, None]
    ends = np.vstack([2 * points[0] - points[1], points, 2 * points[-1] - points[-2]])
    at = np.linspace(0, len(points) - 1, count)
    first = np.minimum(at.astype(int), len(points) - 2)
    t = (at - first)[:, None]
    a, b, c, d = (ends[first + step] for step in range(4))
    return b + 0.5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))


class Volume:
    """[melt] is how far around itself it draws others in when it joins them."""
    melt = 0.0
    tone = 0

    def box(self):
        """Its lowest and highest corner."""
        raise NotImplementedError

    def distance(self, points):
        raise NotImplementedError

    def tones(self, points, distance):
        share = np.zeros((len(points), TONES))
        share[:, self.tone] = 1.0
        return share

    def seen(self, points, margin):
        """Distances and tones, worked out only for points closer than [margin] to its box."""
        low, high = self.box()
        near = np.all((points > low - margin) & (points < high + margin), axis=1)
        distance, tones = np.full(len(points), FAR), np.zeros((len(points), TONES))
        if near.any():
            distance[near] = self.distance(points[near])
            tones[near] = self.tones(points[near], distance[near])
        return distance, tones


class Tube(Volume):
    """Follows a line, as wide as [widths] say. [flat] is how deep it is toward [up], as a share of its
    width."""

    def __init__(self, path, widths, tone=0, melt=0.1, flat=1.0, up=(0, 1, 0), steps=5):
        rows = np.column_stack([np.asarray(path, float), np.asarray(widths, float)])
        rows = curve(rows, (len(rows) - 1) * steps + 1) if len(rows) > 2 else rows
        self.path, self.widths = rows[:, :3], np.maximum(rows[:, 3], 0.01)
        self.tone, self.melt, self.flat, self.up = tone, melt, flat, unit(up)

    def box(self):
        wide = self.widths[:, None]
        return (self.path - wide).min(axis=0), (self.path + wide).max(axis=0)

    def distance(self, points):
        nearest = np.full(len(points), FAR)
        for a, b, wide, narrow in zip(self.path, self.path[1:], self.widths, self.widths[1:]):
            way = b - a
            off = points - a
            share = np.clip(off @ way / max(way @ way, 1e-9), 0, 1)
            off = off - share[:, None] * way
            if self.flat != 1.0:
                up = unit(self.up - way * (self.up @ way) / max(way @ way, 1e-9))
                off = off + np.outer(off @ up, up) * (1 / self.flat - 1)
            nearest = np.minimum(nearest, np.linalg.norm(off, axis=1) - wide - share * (narrow - wide))
        return nearest * min(self.flat, 1.0)


class Ball(Volume):
    """An egg with these three half-widths, turned by [basis], whose rows are its own axes."""

    def __init__(self, at, radii, tone=0, melt=0.2, basis=np.eye(3)):
        self.at, self.radii = np.asarray(at, float), np.broadcast_to(np.asarray(radii, float), 3)
        self.tone, self.melt, self.basis = tone, melt, np.asarray(basis, float)

    def box(self):
        return self.at - self.radii.max(), self.at + self.radii.max()

    def distance(self, points):
        off = (points - self.at) @ self.basis.T
        near = np.linalg.norm(off / self.radii, axis=1)
        steep = np.linalg.norm(off / self.radii ** 2, axis=1)
        return near * (near - 1) / np.maximum(steep, 1e-6)


class Band(Volume):
    """A round plate: [half] as thick as [along] is long, [wide] and, toward [up], [deep]."""

    def __init__(self, at, along, half, wide, deep=None, up=(0, 1, 0), tone=0, melt=0.04, edge=0.08):
        self.at, self.along, self.half, self.edge = np.asarray(at, float), unit(along), half, edge
        self.up = unit(np.asarray(up, float) - self.along * np.dot(up, self.along))
        self.side, self.wide, self.deep = np.cross(self.along, self.up), wide, deep or wide
        self.tone, self.melt = tone, melt

    def box(self):
        reach = np.hypot(max(self.wide, self.deep), self.half)
        return self.at - reach, self.at + reach

    def distance(self, points):
        off = points - self.at
        x, y = off @ self.side, off @ self.up
        near = np.sqrt((x / self.wide) ** 2 + (y / self.deep) ** 2)
        steep = np.sqrt((x / self.wide ** 2) ** 2 + (y / self.deep ** 2) ** 2)
        both_ways = np.stack([near * (near - 1) / np.maximum(steep, 1e-6), np.abs(off @ self.along) - self.half]) + self.edge
        return np.linalg.norm(np.maximum(both_ways, 0), axis=0) + np.minimum(both_ways.max(axis=0), 0) - self.edge


class Slab(Volume):
    """A box with round edges."""

    def __init__(self, at, half, edge=0.1, tone=0, melt=0.1, basis=np.eye(3)):
        self.at, self.half, self.edge = np.asarray(at, float), np.asarray(half, float), edge
        self.tone, self.melt, self.basis = tone, melt, np.asarray(basis, float)

    def box(self):
        return self.at - np.linalg.norm(self.half), self.at + np.linalg.norm(self.half)

    def distance(self, points):
        off = np.abs((points - self.at) @ self.basis.T) - self.half + self.edge
        return np.linalg.norm(np.maximum(off, 0), axis=1) + np.minimum(off.max(axis=1), 0) - self.edge


class Loft(Volume):
    """Stands upright: rows of height, half-width, half-depth and how far back its middle is. [folds] are
    (how many, how deep, from which height on, up to which)."""

    def __init__(self, rows, tone=0, melt=0.3, folds=None, edge=0.3):
        rows = np.array([list(row) + [0.0] * (4 - len(row)) for row in rows], float)
        self.rows = curve(rows, (len(rows) - 1) * 6 + 1)
        self.tone, self.melt, self.folds, self.edge = tone, melt, folds, edge

    def box(self):
        wide, deep = self.rows[:, 1].max(), (self.rows[:, 2] + np.abs(self.rows[:, 3])).max()
        return np.array([-wide, self.rows[0, 0], -deep]), np.array([wide, self.rows[-1, 0], deep])

    def distance(self, points):
        height = points[:, 1]
        wide, deep, back = (np.interp(height, self.rows[:, 0], self.rows[:, column]) for column in (1, 2, 3))
        x, z = points[:, 0], points[:, 2] - back
        if self.folds:
            count, much, full, none = self.folds
            waves = 1 + much * np.cos(np.arctan2(x, -z) * count) * np.clip((none - height) / (none - full), 0, 1)
            wide, deep = wide * waves, deep * waves
        near = np.sqrt((x / wide) ** 2 + (z / deep) ** 2)
        steep = np.sqrt((x / wide ** 2) ** 2 + (z / deep ** 2) ** 2)
        around = near * (near - 1) / np.maximum(steep, 1e-6) + self.edge
        above = np.maximum(self.rows[0, 0] - height, height - self.rows[-1, 0]) + self.edge
        corner = np.linalg.norm(np.maximum(np.stack([around, above]), 0), axis=0)
        return (corner + np.minimum(np.maximum(around, above), 0) - self.edge) * 0.85


class Joined(Volume):
    """Several as one. Each melts into those before it, as far as its own [melt] says."""

    def __init__(self, *parts, melt=0.1):
        self.parts, self.melt = parts, melt

    def box(self):
        boxes = [part.box() for part in self.parts]
        return np.min([low for low, _ in boxes], axis=0), np.max([high for _, high in boxes], axis=0)

    def seen(self, points, margin):
        distance, tones = self.parts[0].seen(points, margin)
        for part in self.parts[1:]:
            other, others = part.seen(points, margin + part.melt)
            melt = max(part.melt, 1e-4)
            share = np.clip(0.5 + 0.5 * (distance - other) / melt, 0, 1)
            distance = distance + (other - distance) * share - melt * share * (1 - share)
            # Colours change on a shorter way than shapes.
            share = np.clip((share - 0.5) * 3 + 0.5, 0, 1)[:, None]
            tones = tones + (others - tones) * share
        return distance, tones


class Carved(Volume):
    """[body] without [tools]. What is cut keeps the body's tone."""

    def __init__(self, body, *tools, melt=None):
        self.body, self.tools, self.melt = body, tools, body.melt if melt is None else melt

    def box(self):
        return self.body.box()

    def seen(self, points, margin):
        distance, tones = self.body.seen(points, margin)
        for tool in self.tools:
            other = -tool.seen(points, margin + tool.melt)[0]
            melt = max(tool.melt, 1e-4)
            share = np.clip(0.5 - 0.5 * (distance - other) / melt, 0, 1)
            distance = distance + (other - distance) * share + melt * share * (1 - share)
        return distance, tones


class Broken(Volume):
    """[body] up to a plane through [at], beyond which it broke off. [way] points to what is gone."""

    def __init__(self, body, at, way, rough=0.2, seed=1):
        self.body, self.at, self.way, self.rough, self.melt = body, np.asarray(at, float), unit(way), rough, body.melt
        chance = np.random.default_rng(seed)
        # Where a stone breaks there are flat faces: the lowest of a few tilted planes.
        self.planes = unit(self.way + chance.normal(0, 0.20, (6, 3)))
        self.offsets = chance.uniform(-0.6, 0.6, 6) * rough

    def box(self):
        return self.body.box()

    def seen(self, points, margin):
        distance, tones = self.body.seen(points, margin)
        faces = np.max((points - self.at) @ self.planes.T - self.offsets, axis=1)
        return np.maximum(distance, faces), tones


class Beyond(Volume):
    """Everything on the far side of a plane through [at]."""

    def __init__(self, at, way, melt=0.1):
        self.at, self.way, self.melt = np.asarray(at, float), unit(way), melt

    def box(self):
        return np.full(3, -FAR), np.full(3, FAR)

    def distance(self, points):
        return (self.at - points) @ self.way


class Turned(Volume):
    """[body] once more, after changing the signs of its axes: turned around, or as in a mirror.
    [swapped] are two tones that change places."""

    def __init__(self, body, melt, signs=(-1, 1, -1), swapped=(0, 0)):
        self.body, self.melt, self.signs, self.order = body, melt, np.array(signs, float), list(range(TONES))
        self.order[swapped[0]], self.order[swapped[1]] = swapped[1], swapped[0]

    def box(self):
        ends = np.array(self.body.box()) * self.signs
        return ends.min(axis=0), ends.max(axis=0)

    def seen(self, points, margin):
        distance, tones = self.body.seen(points * self.signs, margin)
        return distance, tones[:, self.order]


def both(body, melt=0.1):
    """[body] and its mirror image on the other side."""
    return Joined(body, Turned(body, melt, (-1, 1, 1)), melt=melt)


class Moved(Volume):
    """[body] somewhere else."""

    def __init__(self, body, by, melt=None):
        self.body, self.by, self.melt = body, np.asarray(by, float), body.melt if melt is None else melt

    def box(self):
        low, high = self.body.box()
        return low + self.by, high + self.by

    def seen(self, points, margin):
        return self.body.seen(points - self.by, margin)
