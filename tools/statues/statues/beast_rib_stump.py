"""The same rib, broken off."""
import numpy as np

from statue_plan import Statue
from statues.beast_rib import bow, rib
from volumes import Broken

STATUE = Statue(Broken(rib(0.55), bow(0.42), np.subtract(bow(0.45), bow(0.40)), 0.45, 4), cell=0.1, triangles=360, reach=0.4)
