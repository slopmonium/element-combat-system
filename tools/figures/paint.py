"""What surfaces are made of, by the names of their materials. The numbers and colours are
those of FigurePaint in the game: a vertex colour's alpha says what kind of surface it is.
Tinted and glowing surfaces hold only a brightness, because the game puts in the emblem's
colour."""

CLOTH, SKIN, HAIR, METAL, TINT, GLOW = 1.0, 0.8, 0.6, 0.4, 0.2, 0.0


def rgb(code):
    return tuple(int(code[i:i + 2], 16) / 255 for i in (0, 2, 4))


def mixed(one, two, share):
    return tuple(a + (b - a) * share for a, b in zip(one, two))


def palette(skin, hair, cloth, under, metal, trim):
    """Material name: colour in sRGB, and kind."""
    white, black = (1.0,) * 3, (0.0,) * 3
    return {
        "skin": (skin, SKIN), "hair": (hair, HAIR), "metal": (metal, METAL), "trim": (trim, METAL), "blade": (mixed(metal, white, 0.15), METAL),
        "cloth": (cloth, CLOTH), "under": (mixed(under, white, 0.06), CLOTH), "leather": (mixed(under, rgb("7a5240"), 0.45), CLOTH), "sole": (mixed(under, black, 0.55), CLOTH),
        "tint": ((0.84,) * 3, TINT), "lining": ((0.50,) * 3, TINT), "glow": ((0.95,) * 3, GLOW),
    }
