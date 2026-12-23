"""The whole modelled face, for one expression."""
from modelled_face import ears, eyes, mouth
from modelled_face.expression import CALM
from modelled_face.part import joined
from modelled_face.skin import Skin


class Face:
    """Gives the same points in the same order for every expression."""

    def __init__(self):
        self._skin = Skin()

    def shaped(self, face=CALM):
        ear, around = ears.ear(), eyes.surroundings(face)
        return joined([
            *self._skin.shaped(face), ear, ear.mirrored(), *mouth.mouth(face),
            *around, *(part.mirrored() for part in around),
            *eyes.eye(face, 1), *(part.mirrored() for part in eyes.eye(face, -1)),
        ])
