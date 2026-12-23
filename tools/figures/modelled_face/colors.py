"""What a face is painted with. sRGB. A colour here is what the light shows, before any shade."""
import numpy as np

from kit.shapes.form import bump
from kit.shapes.paint import rgb
from modelled_face import lines
from modelled_face.part import mix, smooth

SKIN = np.array(rgb("e8b594"))
ROSE, WARM = np.array(rgb("e88f7c")), np.array(rgb("cf8a70"))
LASH, LASH_SOFT = np.array(rgb("36202e")), np.array(rgb("6a3c3e"))
BROW = np.array(rgb("42304c"))
LIP = np.array(rgb("dc7f70"))
CREASE = np.array(rgb("bd8168"))
WATERLINE = np.array(rgb("dfa78c"))
LIP_LINE, MOUTH, MOUTH_DEEP = np.array(rgb("7c3b3a")), np.array(rgb("8c3a40")), np.array(rgb("5a2028"))
TEETH, TONGUE = np.array(rgb("f4ecec")), np.array(rgb("d0686a"))
WHITE, WHITE_SHADE = np.array(rgb("f7f2f5")), np.array(rgb("c4bdd4"))
PUPIL = np.array(rgb("2e1512"))
IRIS_TOP, IRIS, IRIS_LOW, IRIS_RIM = np.array(rgb("94742a")), np.array(rgb("e4c650")), np.array(rgb("fbe291")), np.array(rgb("664a22"))
GLINT = np.array(rgb("ffffff"))


def skin(places):
    """For places seen from the front. Behind the ears it is plain."""
    x, y = np.abs(places[:, 0]), places[:, 1]
    paint = np.tile(SKIN, (len(places), 1))
    cheek = smooth(0.0290, 0.0, np.hypot(x - 0.0465, (y - 0.0600) * 1.25))
    paint = mix(paint, ROSE, cheek * 0.19)
    eye = lines.EYE
    above = bump(x, eye[0] + 0.002, 0.016) * smooth(eye[1] + 0.002, eye[1] + 0.010, y) * smooth(eye[1] + 0.021, eye[1] + 0.013, y)
    paint = mix(paint, WARM, above * 0.15)
    across = np.sqrt(np.clip(1 - (x / 0.0082) ** 2, 0, 1)) # lips end in points
    lower = across * smooth(1.0, 0.45, np.abs(y - 0.0281) / (0.0001 + 0.0033 * across))
    upper = across * smooth(1.0, 0.45, np.abs(y - 0.0315) / (0.0001 + 0.0022 * across))
    paint = mix(paint, LIP, lower * 0.34 + upper * 0.20)
    nose = bump(x, 0, 0.0045) * smooth(0.0515, 0.0480, y) * smooth(0.0430, 0.0470, y)
    return mix(paint, WARM, nose * 0.32)
