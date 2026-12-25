"""How the Homestead is built: the measures of its trunk, its legs and its shell. The trunk is flat and wide,
because most of it is inside of the shell, and the legs are pillars."""
import numpy as np

from characters.beast_parts import Leg, Trunk

TRUNK = Trunk([
    (0.400, 0.262, 0.050, 0.030, 0.040), (0.345, 0.262, 0.160, 0.060, 0.066), (0.235, 0.258, 0.225, 0.080, 0.070), (0.125, 0.256, 0.245, 0.090, 0.072),
    (-0.010, 0.256, 0.250, 0.090, 0.072), (-0.140, 0.256, 0.245, 0.090, 0.072), (-0.260, 0.260, 0.215, 0.085, 0.072), (-0.350, 0.276, 0.145, 0.080, 0.070),
    (-0.415, 0.300, 0.094, 0.068, 0.064), (-0.485, 0.330, 0.076, 0.062, 0.060), (-0.555, 0.350, 0.070, 0.062, 0.058),
], [0] * 7 + [0.05, 0.12, 0.2, 0.2], [("neck", -0.400, 0.04), ("torso", -0.080, 0.05), ("waist", 0.100, 0.05)])
FORE_LEG = Leg((5, 7), [
    ((0.232, 0.205, -0.225), 0.066, 0.080, "hide"), ((0.252, 0.150, -0.205), 0.062, 0.068, "hide"), ((0.250, 0.075, -0.228), 0.062, 0.066, "dark"),
    ((0.250, 0.030, -0.250), 0.080, 0.088, "dark"), ((0.250, 0.002, -0.254), 0.084, 0.092, "dark"),
], [{"arm": 0.7, "shoulder": 0.3}, {"arm": 0.5, "fore": 0.5}, {"fore": 0.6, "hand": 0.4}, {"hand": 0.6, "fingers": 0.4}, {"hand": 0.6, "fingers": 0.4}])
HIND_LEG = Leg((1, 3), [
    ((0.212, 0.200, 0.250), 0.064, 0.082, "hide"), ((0.232, 0.145, 0.232), 0.060, 0.068, "hide"), ((0.228, 0.075, 0.262), 0.060, 0.064, "dark"),
    ((0.228, 0.030, 0.240), 0.076, 0.084, "dark"), ((0.228, 0.002, 0.236), 0.080, 0.088, "dark"),
], [{"leg": 1}, {"leg": 0.5, "shin": 0.5}, {"shin": 0.6, "foot": 0.4}, {"foot": 0.6, "toes": 0.4}, {"foot": 0.6, "toes": 0.4}])

## The shell, from inside of its rim to its top: height, half-width and half-length.
SHELL = [(0.300, 0.290, 0.360), (0.212, 0.335, 0.420), (0.205, 0.372, 0.458), (0.258, 0.384, 0.470), (0.345, 0.345, 0.420), (0.425, 0.262, 0.320), (0.478, 0.150, 0.185), (0.488, 0.0, 0.0)]
RIM = 3 ## the ring of it that is widest


def shell(degrees, level):
    """A point on the shell: around it from the front toward its right, and between the rings of SHELL. The
    rim is raised over the head and a little over each leg."""
    table = np.array(SHELL)
    height, wide, long = (np.interp(level, np.arange(len(table)), table[:, i]) for i in range(3))
    angle = np.radians(degrees)
    low = np.clip((RIM + 1 - np.asarray(level, float)) / 2, 0, 1)
    rise = 0.105 * np.exp(-((np.degrees(np.arctan2(np.sin(angle), np.cos(angle))) / 26.0) ** 2)) + 0.022 * np.abs(np.sin(angle)) * np.abs(np.cos(angle)) * 2
    return np.stack(np.broadcast_arrays(np.sin(angle) * wide, height + rise * low, -np.cos(angle) * long), axis=-1)
