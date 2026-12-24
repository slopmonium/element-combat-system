"""How the Hound is built: the measures of its trunk and legs."""
import numpy as np

from characters.beast_parts import Leg, Trunk

LONGER = 0.15 ## metres that lie between the front and the hind legs beyond the length its numbers were written for


def back(along):
    """Where a place along the body lies once the body is longer: all behind the ribs moves back."""
    return along + LONGER * float(np.clip((along + 0.10) / 0.11, 0.0, 1.0))


def longer(place):
    x, y, along = place
    return x, y, back(along)


_RINGS = [(back(along), *ring) for along, *ring in [
    (0.270, 0.475, 0.034, 0.030, 0.034), (0.232, 0.460, 0.074, 0.050, 0.062), (0.165, 0.450, 0.110, 0.082, 0.100), (0.080, 0.465, 0.094, 0.080, 0.086),
    (0.010, 0.490, 0.084, 0.076, 0.074), (-0.030, 0.496, 0.092, 0.084, 0.088), (-0.068, 0.507, 0.114, 0.103, 0.115), (-0.140, 0.520, 0.144, 0.128, 0.155), (-0.220, 0.530, 0.150, 0.130, 0.165),
    (-0.300, 0.545, 0.118, 0.104, 0.135), (-0.360, 0.560, 0.090, 0.084, 0.095), (-0.415, 0.565, 0.070, 0.068, 0.070),
]]
TRUNK = Trunk(_RINGS, [0] * 8 + [0.05, 0.12, 0.2, 0.2], [("neck", -0.310, 0.03), ("torso", back(-0.085), 0.05), ("waist", back(0.030), 0.05)])
_FORE = [
    ((0.152, 0.410, -0.225), 0.058, 0.088, "hide"), ((0.150, 0.325, -0.175), 0.046, 0.060, "hide"), ((0.140, 0.225, -0.190), 0.035, 0.043, "hide"),
    ((0.138, 0.130, -0.204), 0.036, 0.042, "dark"), ((0.139, 0.088, -0.222), 0.046, 0.056, "dark"), ((0.142, 0.048, -0.262), 0.070, 0.088, "dark"), ((0.142, 0.002, -0.270), 0.073, 0.094, "dark"),
]
_HIND = [(longer(place), *ring) for place, *ring in [
    ((0.124, 0.365, 0.122), 0.058, 0.090, "hide"), ((0.130, 0.290, 0.088), 0.046, 0.066, "hide"), ((0.118, 0.225, 0.155), 0.030, 0.038, "hide"),
    ((0.112, 0.168, 0.230), 0.026, 0.032, "dark"), ((0.112, 0.090, 0.208), 0.030, 0.034, "dark"), ((0.114, 0.042, 0.168), 0.052, 0.068, "dark"), ((0.114, 0.002, 0.160), 0.055, 0.073, "dark"),
]]
_FORE_JOINTS = [{"arm": 0.75, "shoulder": 0.25}, {"arm": 0.5, "fore": 0.5}, {"fore": 1}, {"fore": 0.55, "hand": 0.45}, {"hand": 1}, {"hand": 0.45, "fingers": 0.55}, {"hand": 0.45, "fingers": 0.55}]
_HIND_JOINTS = [{"leg": 1}, {"leg": 0.5, "shin": 0.5}, {"shin": 1}, {"shin": 0.5, "foot": 0.5}, {"foot": 1}, {"foot": 0.45, "toes": 0.55}, {"foot": 0.45, "toes": 0.55}]
FORE_LEG, HIND_LEG = Leg((7, 9), _FORE, _FORE_JOINTS), Leg((1, 3), _HIND, _HIND_JOINTS)
