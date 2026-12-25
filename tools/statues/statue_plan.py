"""What a statue is."""
from dataclasses import dataclass

from volumes import Volume


@dataclass
class Statue:
    volume: Volume
    cell: float ## how fine its skin is drawn at first, in metres
    triangles: int ## how many are left for the game
    reach: float ## how wide the creases are that get shade
