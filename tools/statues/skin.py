"""Draws one closed skin around a volume: a point in every small cube that the surface passes
through, joined to those beside it."""
import numpy as np

BATCH = 400_000
COARSE = 6 ## small cubes along the side of a large one


def drawn(volume, cell):
    """Points and four-sided faces."""
    low, high = volume.box()
    low, high = low - 3 * cell, high + 3 * cell
    counts = np.ceil((high - low) / cell).astype(int) + 1
    axes = [low[axis] + np.arange(counts[axis]) * cell for axis in range(3)]
    field = _field(volume, axes, cell)
    inside = field < 0
    cubes = np.zeros(counts - 1, int)
    corners = np.array([[x, y, z] for x in (0, 1) for y in (0, 1) for z in (0, 1)])
    for x, y, z in corners:
        cubes += inside[x:counts[0] - 1 + x, y:counts[1] - 1 + y, z:counts[2] - 1 + z]
    crossed = (cubes > 0) & (cubes < 8)
    places = np.argwhere(crossed)
    numbers = np.full(counts - 1, -1)
    numbers[crossed] = np.arange(len(places))
    points = low + _middles(field, places, corners) * cell
    return settled(volume, points, cell), _faces(inside, numbers)


def _field(volume, axes, cell):
    """The distance everywhere, but worked out only in large cubes that the surface can pass through."""
    counts = [len(axis) for axis in axes]
    starts = [np.arange(0, count, COARSE) for count in counts]
    first = np.stack(np.meshgrid(*starts, indexing="ij"), axis=-1).reshape(-1, 3)
    low = np.array([axis[0] for axis in axes])
    reach = COARSE * cell * 0.9
    middle = _seen(volume, low + (first + (COARSE - 1) / 2) * cell, reach * 3)
    field = np.where(middle < 0, -1.0, 1.0).reshape([len(each) for each in starts])
    for axis in range(3):
        field = np.repeat(field, COARSE, axis)
    field = field[:counts[0], :counts[1], :counts[2]].copy()
    steps = np.stack(np.meshgrid(*[np.arange(COARSE)] * 3, indexing="ij"), axis=-1).reshape(-1, 3)
    close = (first[np.abs(middle) < reach * 1.6][:, None] + steps).reshape(-1, 3)
    close = close[np.all(close < counts, axis=1)]
    field[tuple(close.T)] = _seen(volume, low + close * cell, 3 * cell)
    return field


def _seen(volume, points, margin):
    return np.concatenate([volume.seen(points[first:first + BATCH], margin)[0] for first in range(0, len(points), BATCH)])


def _middles(field, places, corners):
    """The middle of where the surface crosses a cube's edges."""
    total, count = np.zeros((len(places), 3)), np.zeros(len(places))
    values = field[tuple((places[:, None] + corners).transpose(2, 0, 1))]
    for one in range(8):
        for other in range(one + 1, 8):
            if np.abs(corners[one] - corners[other]).sum() != 1:
                continue
            a, b = values[:, one], values[:, other]
            cut = (a < 0) != (b < 0)
            share = np.divide(a, a - b, out=np.zeros_like(a), where=cut)
            total += np.where(cut[:, None], corners[one] + share[:, None] * (corners[other] - corners[one]), 0)
            count += cut
    return places + total / count[:, None]


def _faces(inside, numbers):
    faces = []
    for axis in range(3):
        one, two = (axis + 1) % 3, (axis + 2) % 3
        here = np.take(inside, range(inside.shape[axis] - 1), axis)
        there = np.take(inside, range(1, inside.shape[axis]), axis)
        at = np.argwhere(here != there)
        at = at[(at[:, one] > 0) & (at[:, two] > 0) & (at[:, one] < inside.shape[one] - 1) & (at[:, two] < inside.shape[two] - 1)]
        out = here[tuple(at.T)]
        ring = []
        for first, second in ((1, 1), (0, 1), (0, 0), (1, 0)):
            beside = at.copy()
            beside[:, one] -= first
            beside[:, two] -= second
            ring.append(numbers[tuple(beside.T)])
        ring = np.stack(ring, axis=1)
        faces.append(np.where(out[:, None], ring, ring[:, ::-1]))
    return np.concatenate(faces)


def slope(volume, points, step):
    """Which way is out."""
    ways = np.stack([volume.seen(points + each, 6 * step)[0] - volume.seen(points - each, 6 * step)[0] for each in np.eye(3) * step], axis=1)
    return ways / np.maximum(np.linalg.norm(ways, axis=1, keepdims=True), 1e-9)


def settled(volume, points, cell):
    """Moves points onto the surface, but never far."""
    for _ in range(2):
        off = np.clip(volume.seen(points, 4 * cell)[0], -0.4 * cell, 0.4 * cell)
        points = points - slope(volume, points, 0.3 * cell) * off[:, None]
    return points


def shade(volume, points, ways, reach):
    """How much stands around each point, 0 for none: creases are darker."""
    dark = np.zeros(len(points))
    for share in (0.35, 0.7, 1.0):
        away = share * reach
        dark += np.clip(1 - volume.seen(points + ways * away, reach)[0] / away, 0, 1) / 3
    return dark
