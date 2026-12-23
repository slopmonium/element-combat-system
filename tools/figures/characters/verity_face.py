"""An experiment: Verity with a modelled face instead of a drawn one. Everything but her head is
made by verity.py. After `figure.py remodel verity_face`, `modelled_face/run.py put verity_face`
adds the face, which needs shape keys and so is a mesh of its own."""
from dataclasses import replace

from characters import verity
from kit.parts import head


def pieces():
    """Without the first ones, which are the head with its smooth face and simple ears."""
    return verity.pieces()[len(head.head()):]


CHARACTER = replace(verity.CHARACTER, pieces=pieces)
