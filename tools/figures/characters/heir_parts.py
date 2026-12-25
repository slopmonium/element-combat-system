"""What the three Heirs have in common: siblings of one house in blackened armour, behind death masks of the ruler whom
they buried. They tore his robe into three, and each wears a part. The crown could not be divided."""
import numpy as np

from characters import foe_parts as foe
from kit.body.skin import HEAD, NECK, TORSO, hanging
from kit.shapes.form import Form, around
from kit.shapes.paint import palette, rgb
from kit.shapes.patch import Pattern, wrap
from kit.shapes.piece import Piece
from settings import TINTED

COLOURS = palette(skin=rgb("d9a884"), hair=rgb("3a2a26"), cloth=rgb("5e2350"), under=rgb("2b2733"), metal=rgb("837f92"), iron=rgb("5b5767"), blade=rgb("c9ccd6"),
                  bone=rgb("ece4d4"), fur=rgb("f2ece0"), trim=rgb("d0a456"), wood=rgb("4b342e"), leather=rgb("46313a"), inner=rgb("1b1720"), **TINTED)
SEAT = 0.226 ## where the crown sits, above the origin of the head


def helm(wide=1.0):
    """Smooth and bare, with a padded ring that waits for a crown, and a curtain of mail down to the shoulders."""
    cap = foe.tube([(-0.020, 0.098 * wide, 0.106, 0.016), (0.090, 0.116 * wide, 0.130, 0.010), (SEAT, 0.120 * wide, 0.136, 0.010), (0.310, 0.098 * wide, 0.114, 0.014), (0.370, 0.040 * wide, 0.050, 0.020)], "metal", 8, (False, True), 22.5)
    ring = foe.tube([(SEAT - 0.016, 0.119 * wide, 0.135, 0.010), (SEAT - 0.012, 0.129 * wide, 0.145, 0.010), (SEAT + 0.012, 0.127 * wide, 0.143, 0.010), (SEAT + 0.018, 0.114 * wide, 0.130, 0.010)], "trim", 8, start=22.5)
    mail = foe.tube([(0.060, 0.106 * wide, 0.116, 0.014), (-0.050, 0.122 * wide, 0.128, 0.012), (-0.105, 0.180, 0.150, 0.006)], "iron", 8, start=22.5)
    return [Piece(cap.merge(ring), "head", HEAD, "cut"), Piece(mail, "head", NECK)]


def death_mask(rows, *marks):
    """The ruler's face as each of them wants to remember it. Its eyes are closed, and light comes through."""
    return foe.mask(rows, marks)


def cuirass(b, waist=0.120, chest=0.172, stripe=None):
    """Drawn in at the waist, with a high collar."""
    rows = [(0.085, waist, waist * 0.88), (0.190, (waist + chest) * 0.48, 0.122), (0.330, chest, 0.146), (0.430, 0.130, 0.106), (0.462, 0.092, 0.090)]
    form = foe.tube([(h, w * b, d * b) for h, w, d in rows], ("iron", "metal", "metal", "trim"), 8, start=22.5)
    pieces = [Piece(form, "torso", TORSO, "cut")]
    if stripe: # down the middle, on the flat face in front
        front = [(h, -(d * b) * np.cos(np.radians(22.5)) - 0.006) for h, _w, d in rows[1:4]]
        half = np.array(stripe)
        points = [(side * wide, h, z) for (h, z), wide in zip(front, half) for side in (-1, 1)]
        pieces.append(Piece(Form().add(points, [(0, 2, 3, 1), (2, 4, 5, 3)], "accent").outward(), "torso", TORSO, "cut"))
    return pieces


def faulds(b, sheet, rows, columns=10):
    """Plates that hang from the waist over the hips."""
    return foe.skirt(b, sheet, rows, ("iron", "metal", "trim")[-(len(rows) - 1):], columns)


def panel(b, sheet, half, long, start=0.0, stuff="cloth", border="trim", point=0.07):
    """A strip of cloth that hangs from the belt, [half] as wide in degrees, [start] degrees from the front."""
    def surface(across, along):
        return around(start + across * half, (0.150 + 0.100 * along) * b, (0.134 + 0.112 * along) * b, 0.060 - along * (long - point + point * (1 - np.abs(across))))
    form = wrap(Pattern(np.array([-1, 0, 1.0]), np.array([0, 0.45, 0.90, 1.0]), lambda _u, v: border if v > 0.90 else stuff), surface, 0.012, "lining")
    return Piece(form, "hips", hanging(sheet))


def crown_sign(on, size, stuff="accent"):
    """The arms of the house, a crown with three points. [on](x, y) gives places on what bears it."""
    half = [(0.0, -0.42), (0.46, -0.42), (0.62, 0.34), (0.27, 0.02), (0.0, 0.56)]
    outline = half + [(-x, y) for x, y in half[:0:-1] if x > 0]
    points = [on(x * size, y * size) for x, y in outline]
    middle = on(0.0, -0.12 * size)
    n = len(points)
    form = Form().add([*points, middle], [(i, (i + 1) % n, n) for i in range(n)], stuff)
    return form
