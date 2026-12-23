"""What is in the opening of an eye, and the lashes, crease and brow around it. All of it is for her
right side, at +X. The eye itself is a shallow dish behind the lids, which cover it like real ones."""
import numpy as np

from modelled_face import colors, lines
from modelled_face.expression import CALM
from modelled_face.part import Part, mix, smooth, turned
from modelled_face.ribbon import ribbon
from modelled_face.surface import seen_at, soft_normals

IRIS = np.array([0.0002, 0.0006]) ## its middle, seen from that of the eye
IRIS_SIZE = np.array([0.0121, 0.0146])
AROUND = 36
BEHIND = 0.0030 ## the skin
DISH = 0.0013 ## how much deeper the middle is


def eye(face=CALM, side=1):
    """[side] is -1 for the eye that will be mirrored, whose glints then have to be on the other."""
    parts = [_white(face), _iris(face, side)]
    middle = lines.EYE + IRIS + np.array([side * face.look[0], face.look[1]])
    parts += [_glint(middle + (side * 0.0040, 0.0050), (0.0034, 0.0040), 1.0), _glint(middle + (side * -0.0046, -0.0062), (0.0017, 0.0019), 0.75)]
    return parts


def surroundings(face=CALM):
    return [*_upper_lash(face), *_lower_lash(face), _crease(face), _brow(face)]


def _dish(places, lift=0.0):
    """Between the curve of the face and a flat plane, so that it is hollow beside the skin."""
    corners = np.array([(-0.018, -0.005), (0.0195, 0.0), (0.0, 0.0129), (0.0, -0.0134)]) + lines.EYE
    known = seen_at(*corners.T)
    plane = np.linalg.lstsq(np.column_stack([corners, np.ones(4)]), known[:, 2], rcond=None)[0]
    points = seen_at(*places.T)
    flat = np.column_stack([places, np.ones(len(places))]) @ plane
    middle = np.exp(-(((places - lines.EYE - IRIS) / (0.012, 0.014)) ** 2).sum(1))
    points[:, 2] = points[:, 2] * 0.45 + flat * 0.55 + BEHIND + DISH * middle - lift
    return points


def _rings(middle, size, radii, paint, lift):
    """A disc on the dish. [paint] is asked for the colours at offsets and radii."""
    turn = np.linspace(0, 2 * np.pi, AROUND, endpoint=False)
    unit = np.stack([np.cos(turn), np.sin(turn)], 1)
    offsets = np.concatenate([[[0, 0]], *(unit * radius for radius in radii)])
    reach = np.concatenate([[0], np.repeat(radii, AROUND)])
    ring = np.concatenate([[0], np.repeat(np.arange(len(radii)), AROUND)])
    points = _dish(middle + offsets * size, lift)
    faces = [(0, 1 + i, 1 + (i + 1) % AROUND) for i in range(AROUND)]
    for row in range(len(radii) - 1):
        faces += [(1 + row * AROUND + i, 1 + (row + 1) * AROUND + i, 1 + (row + 1) * AROUND + (i + 1) % AROUND, 1 + row * AROUND + (i + 1) % AROUND) for i in range(AROUND)]
    normals = soft_normals(points)
    return Part(points, turned(points, faces, normals), paint(offsets, reach, ring), normals)


def _white(face):
    """Reaches a little behind the lids on all sides, wherever they are."""
    upper, lower = lines.lids(CALM)
    loop = np.concatenate([upper, lower[-2:0:-1]])
    count, shares = len(loop), (0.35, 0.52, 0.66, 0.78, 0.89, 1.0, 1.10)
    places = np.concatenate([[lines.EYE], *(lines.EYE + (loop - lines.EYE) * share for share in shares)])
    points = _dish(places)
    faces = [(0, 1 + i, 1 + (i + 1) % count) for i in range(count)]
    for row in range(len(shares) - 1):
        faces += [(1 + row * count + i, 1 + (row + 1) * count + i, 1 + (row + 1) * count + (i + 1) % count, 1 + row * count + (i + 1) % count) for i in range(count)]
    lid = np.interp(places[:, 0], upper[:, 0], upper[:, 1])
    shade = smooth(0.0095, 0.0040, lid - places[:, 1])
    normals = soft_normals(points)
    return Part(points, turned(points, faces, normals), mix(colors.WHITE, colors.WHITE_SHADE, shade), normals)


def _iris(face, side):
    """Rings of colour: pupil, iris, rim. Lines between colours are two rings in one place."""
    radii = (0.33, 0.37, 0.55, 0.72, 0.84, 0.90, 1.0)

    def paint(offsets, reach, ring):
        up = offsets[:, 1]
        color = mix(colors.IRIS_TOP, colors.IRIS, smooth(0.75, -0.05, up))
        color = mix(color, colors.IRIS_LOW, smooth(-0.05, -0.72, up) * smooth(0.36, 0.60, reach))
        color = mix(color, colors.IRIS_TOP * 0.62, smooth(0.45, 0.85, up) * 0.8)
        rim = mix(colors.IRIS_RIM, colors.IRIS, 0.35 * smooth(-0.4, -1.0, up))
        color = np.where((reach > 0.87)[:, None], rim, color)
        return np.where((reach < 0.35)[:, None], colors.PUPIL, color)
    return _rings(lines.EYE + IRIS + (side * face.look[0], face.look[1]), IRIS_SIZE, radii, paint, 0.0004)


def _glint(middle, size, strength):
    def paint(offsets, reach, ring):
        return mix(colors.IRIS_LOW, colors.GLINT, np.full(len(reach), strength))
    disc = _rings(middle, np.array(size), (1.0,), paint, 0.0011)
    return disc


def _upper_lash(face):
    """Heavy along the lid, leaving it at the outer corner, with two more points before that."""
    upper, _lower = lines.lids(face)
    down = face.closed * (1 - face.laughing) # lashes of a closed eye point down
    corner = upper[-1]
    wing = corner + np.array([(0.0002, 0.0018), (0.0030, 0.0028), (0.0070, 0.0058)]) * (1, 1 - 0.75 * down) - (0, 0.0012 * down)
    line = lines.evenly(np.concatenate([upper[:-3:2], wing]), 28)
    along = np.linspace(0, 1, len(line))
    thick = np.interp(along, [0, 0.10, 0.35, 0.65, 0.84, 1.0], [0.0008, 0.0026, 0.0046, 0.0052, 0.0044, 0.0]) * (1 - 0.18 * face.closed)
    way = np.gradient(line, axis=0)
    out = np.stack([-way[:, 1], way[:, 0]], 1) / np.linalg.norm(way, axis=1, keepdims=True)
    line = line + out * (thick * 0.5 - 0.0007)[:, None]
    color = mix(colors.LASH_SOFT, colors.LASH, smooth(0.0, 0.30, along))
    parts = [ribbon(line, thick, [0.0002, 0.0004, 0.0008, 0.0012, 0.0022], color, [0.0004, 0.0016, 0.0022, 0.0022, 0.0002], lean=-0.45, ink=0.85, grows=(1.0, 0.06))]
    for at, reach, up, low in ((19, 0.0078, (0.62, 0.78), (0.45, -0.89)), (22, 0.0074, (0.80, 0.60), (0.70, -0.71))):
        aim = np.array(up) * (1 - down) + np.array(low) * down
        aim, reach = aim / np.linalg.norm(aim), reach * (1 - 0.42 * down)
        aside = np.array([aim[1], -aim[0]]) * (1 - 2 * down)
        root = line[at]
        path = np.array([root - aim * 0.001, root + aim * reach * 0.45 + aside * 0.0006, root + aim * reach * 0.8 + aside * 0.0004, root + aim * reach - aside * 0.0006])
        parts.append(ribbon(lines.evenly(path, 7), [0.0042, 0.0032, 0.0018, 0.0], [0.0008, 0.0016, 0.0024], colors.LASH, [0.0010, 0.0006, 0.0], ink=0.35))
    return parts


def _lower_lash(face):
    """A thin line under the outer half."""
    _upper, lower = lines.lids(face)
    line = lower[5:] - (0, 0.0003)
    color = mix(colors.LASH_SOFT, colors.LASH, np.linspace(0, 1, len(line)))
    return [ribbon(line, [0.0, 0.0006, 0.0011, 0.0018], 0.0002, color, 0.0003, ink=0.40, grows=(0.1, 1.0))]


def _crease(face):
    """The fold above the upper lid. It goes along with half of what the lid does."""
    calm, upper = lines.lids(CALM)[0], lines.lids(face)[0]
    line = (lines.EYE + (calm - lines.EYE) * (1.10, 1.0) + (0.0006, 0.0062) + (upper - calm) * 0.22)[6:-3]
    return ribbon(line, [0.0001, 0.0008, 0.0010, 0.0007, 0.0001], 0.0002, colors.CREASE, 0.0001)


def _brow(face):
    line = lines.brow(face)
    return ribbon(line, [0.0026, 0.0040, 0.0036, 0.0023, 0.0], 0.0003, colors.BROW, 0.0011, ink=0.50)
