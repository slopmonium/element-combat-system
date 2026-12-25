"""The shin that broke off, from the knee at 0 downward."""
from statue_plan import Statue
from statues.king_body import shin
from volumes import Broken

STATUE = Statue(Broken(shin(), (0, 0.2, 0), (0.15, 1, -0.1), 0.5, 11), cell=0.12, triangles=2600, reach=0.6)
