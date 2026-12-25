"""Parts of birds, measured like those of beasts from the floor below them. A bird is modelled as it glides,
its wings stretched out to its sides. Feathers are blades of few faces that lie over each other like tiles."""
from dataclasses import dataclass

import numpy as np

from characters.beast_parts import FIVE
from kit.shapes.form import Form, sweep, unit
from kit.shapes.piece import Piece

UP = np.array((0.0, 1.0, 0.0))
DIAMOND = [(1, 0), (0, 1), (-1, 0), (0, -1)]


@dataclass(frozen=True)
class Feather:
    ## Where it grows, which way it points, how long and how broad it is.
    root: tuple
    way: tuple
    long: float
    wide: float
    ## What it is made of on its upper side, from the root to the tip: (share of its length where that ends, stuff).
    bands: tuple = ((1.0, "hide"),)
    ## The same for all of its lower side.
    below: str = "under"
    ## Degrees that it is turned about its length, so that its neighbour can lie over its edge.
    roll: float = 0.0
    ## How far its tip bends up, in metres.
    curl: float = 0.0
    ## How broad it is at places along it, for its width.
    outline: tuple = ((0.0, 0.55), (0.35, 0.95), (0.72, 1.0), (1.0, 0.0))


def feather(one):
    """A blade with a ridge above and a flat side below."""
    way = unit(np.array(one.way, float))
    side = unit(np.cross(way, UP))
    turn = np.radians(one.roll)
    side, up = side * np.cos(turn) + np.cross(side, way) * np.sin(turn), np.cross(side, way) * np.cos(turn) - side * np.sin(turn)
    ends = [end for end, _stuff in one.bands]
    shares = sorted({share for share, _wide in one.outline} | set(ends))
    wide = np.interp(shares, *zip(*one.outline)) * one.wide / 2
    points, faces, kinds = [], [], []
    for share, half in zip(shares[:-1], wide):
        middle = np.array(one.root) + way * one.long * share + up * one.curl * share ** 2
        points += [middle - side * half, middle + up * half * 0.22, middle + side * half]
    points.append(np.array(one.root) + way * one.long + up * one.curl)
    tip = len(points) - 1
    for i, share in enumerate(shares[:-1]):
        a, b, c = i * 3, i * 3 + 1, i * 3 + 2
        above = next(stuff for end, stuff in one.bands if share < end)
        last = i == len(shares) - 2
        faces += [(a, tip, b), (b, tip, c), (a, c, tip)] if last else [(a, a + 3, b + 3, b), (b, b + 3, c + 3, c), (a, c, c + 3, a + 3)]
        kinds += [above, above, one.below]
    form = Form().add(points, faces, kinds)
    first = form.points[list(faces[0])]
    if np.cross(first[1] - first[0], first[2] - first[0]) @ up < 0:
        form.faces = [face[::-1] for face in form.faces]
    return form


def plate(rows, above, below):
    """The arm of a wing with the skin before and behind it. Rows from the body out: how far out, height, the
    places along of its front edge and its back edge, and how thick it is."""
    points = []
    for out, height, front, back, thick in rows:
        deep = back - front
        points += [(out, height, front), (out, height + thick * 0.62, front + deep * 0.28), (out, height, back), (out, height - thick * 0.38, front + deep * 0.24)]
    faces, kinds = [], []
    for row in range(len(rows) - 1):
        a, b = row * 4, row * 4 + 4
        faces += [(a + i, a + (i + 1) % 4, b + (i + 1) % 4, b + i) for i in range(4)]
        kinds += [above, above, below, below]
    end = len(points) - 4
    return Form().add(points, faces + [(3, 2, 1, 0), (end, end + 1, end + 2, end + 3)], kinds + [above] * 2).outward()


def talon(ball, way, long, wide, claw, stuff="dark"):
    """A toe that arches over the ground, and its curved claw. [way] is its direction, seen from above."""
    way, ball = unit(np.array((way[0], 0.0, way[1]))), np.array(ball, float)
    toe = sweep([ball - way * wide, ball + UP * wide * 0.7 + way * long * 0.25, ball + UP * wide * 0.9 + way * long * 0.70, ball - UP * wide * 0.2 + way * long], [wide, wide * 1.05, wide * 0.85, wide * 0.3], stuff, UP, section=DIAMOND)
    root = ball + way * long * 0.82 + UP * wide * 0.5
    hook = sweep([root, root + way * claw * 0.30 + UP * wide * 0.25, root + way * claw * 0.66 - UP * claw * 0.30, root + way * claw * 0.62 - UP * claw * 0.88], [wide * 0.6, wide * 0.72, wide * 0.5, 0.001], "metal", UP, section=[(1, -0.6), (0, 1), (-1, -0.6)])
    return Form().merge(toe, hook)


def trousers(path, widths, stuff="hide"):
    """The feathers around a thigh."""
    return sweep(path, widths, stuff, (0, 0, -1), section=FIVE)


def grown(feathers, follow, finish="cut"):
    """Feathers that move together, as one piece."""
    return Piece(Form().merge(*(feather(each) for each in feathers)), "floor", follow, finish)
