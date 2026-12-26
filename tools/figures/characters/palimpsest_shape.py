"""How the Palimpsest is built: the measures of its trunk, legs and head, in a scale at which its shoulders are as high as a
Behemoth's hump. It slopes from high shoulders down to low hips, with a deep chest and hardly any belly."""
import numpy as np

from characters.beast_parts import Leg, Trunk

TRUNK = Trunk(
    [(0.400, 0.360, 0.045, 0.035, 0.045), (0.350, 0.365, 0.092, 0.070, 0.085), (0.270, 0.378, 0.116, 0.088, 0.108), (0.190, 0.398, 0.096, 0.085, 0.086),
     (0.090, 0.432, 0.082, 0.085, 0.076), (0.000, 0.465, 0.110, 0.112, 0.122), (-0.090, 0.495, 0.144, 0.146, 0.172), (-0.180, 0.515, 0.166, 0.166, 0.196),
     (-0.255, 0.520, 0.170, 0.166, 0.190), (-0.330, 0.508, 0.146, 0.146, 0.164), (-0.410, 0.486, 0.118, 0.120, 0.132), (-0.490, 0.466, 0.100, 0.100, 0.106), (-0.560, 0.456, 0.084, 0.084, 0.084)],
    [0] * 9 + [0.08, 0.15, 0.2, 0.2],
    [("neck", -0.370, 0.03), ("torso", -0.020, 0.05), ("waist", 0.130, 0.05)],
)
FORE_LEG = Leg((7, 9), [
    ((0.194, 0.455, -0.265), 0.066, 0.104, "hide"), ((0.206, 0.372, -0.225), 0.054, 0.078, "hide"), ((0.202, 0.290, -0.202), 0.044, 0.054, "hide"),
    ((0.198, 0.200, -0.230), 0.050, 0.058, "hide"), ((0.196, 0.112, -0.256), 0.042, 0.048, "dark"),
    ((0.200, 0.044, -0.326), 0.088, 0.110, "dark"), ((0.200, 0.002, -0.332), 0.092, 0.116, "dark"),
], [{"arm": 0.7, "shoulder": 0.3}, {"arm": 1}, {"arm": 0.5, "fore": 0.5}, {"fore": 1}, {"fore": 0.5, "hand": 0.5}, {"hand": 0.45, "fingers": 0.55}, {"hand": 0.45, "fingers": 0.55}], (1, 2))
HIND_LEG = Leg((1, 3), [
    ((0.126, 0.300, 0.240), 0.058, 0.098, "hide"), ((0.140, 0.235, 0.194), 0.050, 0.072, "hide"), ((0.130, 0.180, 0.255), 0.035, 0.043, "hide"),
    ((0.122, 0.116, 0.312), 0.032, 0.038, "dark"), ((0.125, 0.040, 0.250), 0.058, 0.080, "dark"), ((0.125, 0.002, 0.244), 0.062, 0.086, "dark"),
], [{"leg": 1}, {"leg": 0.5, "shin": 0.5}, {"shin": 1}, {"shin": 0.4, "foot": 0.6}, {"foot": 0.45, "toes": 0.55}, {"foot": 0.45, "toes": 0.55}])

## The head is modelled looking straight ahead with its joint at the first place, and worn at the second.
MODELLED, WORN, LARGER, BOWED = (0, 0.66, -0.39), (0, 0.440, -0.540), 1.28, np.radians(12)


def worn(place):
    x, y, z = np.subtract(place, MODELLED) * LARGER
    return tuple(float(each) for each in np.add(WORN, (x, y * np.cos(BOWED) + z * np.sin(BOWED), z * np.cos(BOWED) - y * np.sin(BOWED))))


def dressed(pieces):
    """Puts on what was modelled on the head."""
    for piece in pieces:
        piece.form.points = [np.array(worn(point)) for point in piece.form.points]
    return pieces


## From the brow to the nose, see beast_parts. Broad to the end, unlike a Hound's.
FACE = [(0.380, 0.792, 0.100, 0.114), (0.432, 0.800, 0.132, 0.160), (0.495, 0.768, 0.124, 0.152), (0.538, 0.722, 0.084, 0.096), (0.620, 0.700, 0.074, 0.080), (0.662, 0.664, 0.052, 0.052)]
JAW = [(0.385, 0.662, 0.092, 0.096), (0.455, 0.642, 0.106, 0.086), (0.560, 0.606, 0.086, 0.064), (0.658, 0.594, 0.056, 0.044)]
