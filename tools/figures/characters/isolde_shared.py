"""DRAFT: what both versions of Isolde share."""
import numpy as np
from kit.body.body import Body
from kit.shapes.paint import palette, rgb
from settings import TINTED

BODY = Body(bulk=0.92, size=0.985, head=1.0, thigh=1.03, shin=1.05, hand=0.95)
VEIL = rgb("9b8cf7")


def _lid(way):
    outer = [(np.cos(a) * 1.0, way * np.sin(a) * 0.52) for a in np.linspace(0, np.pi, 15)]
    inner = [(np.cos(a) * 0.80, way * np.sin(a) * 0.38) for a in np.linspace(np.pi, 0, 15)]
    return [(x, y + 0.10) for x, y in outer + inner]


## The eye of the Veil, y up.
EYE = [_lid(1), _lid(-1), [(np.cos(a) * 0.24, 0.10 + np.sin(a) * 0.24) for a in np.linspace(0, 2 * np.pi, 13)[:-1]]] + [[(x - 0.06, -0.52), (x + 0.06, -0.52), (x + 0.06, low), (x - 0.06, low)] for x, low in ((-0.44, -0.80), (0.0, -0.96), (0.44, -0.80))]


def colours(**more):
    return palette(skin=rgb("f4d9c9"), hair=rgb("62548f"), cloth=rgb("6153a0"), under=rgb("3a3260"), metal=rgb("d8d0ea"), trim=rgb("dcb872"),
                   pale=rgb("e2daf0"), stocking=rgb("453c72"), page=rgb("f4ead2"), ink=rgb("8d7f9c"), inner=rgb("9a88d2"), **TINTED, **more)
