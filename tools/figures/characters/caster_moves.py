"""What the Orator does while nobody comes, beyond the moves that were carried over from the game. Each
begins and ends in the same pose, because one round follows the other."""
from kit.moves.poses import Keyed, by

## The staff stands upright beside them.
STAFF = {"hand": [(0, (0.33, 1.02, -0.20))], "aim": [(0, (0.03, 1.0, -0.03))], "elbow_r": [(0, (0.75, -0.25, 0.60))]}
LEFT = {"left_aim": [(0, (0.25, -0.45, -0.86))], "left_flat": [(0, (0.05, 0.90, -0.45))], "elbow_l": [(0, (-0.80, -0.45, 0.35))], "left_curl": [(0, 0.15)]}


def _lines(begin, end, first, each, seconds, count, high):
    """A hand that follows [count] lines from left to right, each a little nearer."""
    keys = []
    for line in range(count):
        at, ahead = first + line * each, line * 0.03
        keys += [(at, (begin[0], high, begin[1] + ahead)), (at + seconds, (end, high, begin[1] + ahead))]
    return keys


## Follows the lines with a finger, and turns the page: 6 seconds.
READ = Keyed(360, STAFF | LEFT | {
    "hips": [(0, by(0, -0.01, 0.02)), (180, by(0.012, -0.012, 0.02)), (360, by(0, -0.01, 0.02))],
    "chest": [(0, (-13, 4, 0)), (95, (-14, -4, 0)), (120, (-13, 4, 0)), (215, (-15, -5, 0)), (250, (-15, -9, 0)), (300, (-12, 9, 0)), (360, (-13, 4, 0))],
    "head": [(0, (-34, 7, 0)), (95, (-35, -6, 0)), (118, (-34, 7, 0)), (215, (-37, -6, 0)), (255, (-34, -12, 0)), (305, (-31, 10, 0)), (360, (-34, 7, 0))],
    "left": [*_lines((-0.17, -0.55), 0.10, 0, 120, 95, 2, 1.08), (245, (0.16, 1.08, -0.52)), (270, (0.02, 1.24, -0.50)), (300, (-0.24, 1.10, -0.50)), (330, (-0.22, 1.09, -0.52)), (360, (-0.17, 1.08, -0.55))],
})


def _scribble():
    """Small strokes along two lines, and a dip into the ink on the left."""
    keys = [(0, (-0.20, 1.03, -0.50))]
    for line in range(2):
        for stroke in range(12):
            keys.append((12 + line * 110 + stroke * 8, (-0.17 + stroke * 0.022, 1.03 + 0.014 * (stroke % 2), -0.50 + line * 0.04 + 0.022 * (stroke % 3 - 1))))
        keys.append((112 + line * 110, (-0.18, 1.06, -0.48 + line * 0.04)))
    return keys + [(250, (-0.33, 1.12, -0.44)), (264, (-0.34, 1.06, -0.44)), (278, (-0.33, 1.13, -0.44)), (300, (-0.20, 1.03, -0.50))]


## Bends low over a desk: 5 seconds.
WRITE = Keyed(300, STAFF | LEFT | {
    "hips": [(0, by(0, -0.03, 0.05)), (300, by(0, -0.03, 0.05))],
    "chest": [(0, (-22, 5, 0)), (105, (-23, -2, 0)), (125, (-22, 5, 0)), (215, (-24, -2, 0)), (262, (-20, 11, 0)), (300, (-22, 5, 0))],
    "head": [(0, (-30, 8, 3)), (105, (-31, -3, 3)), (122, (-30, 8, 3)), (215, (-32, -3, 3)), (262, (-24, 16, 0)), (300, (-30, 8, 3))],
    "left": _scribble(),
})

def _reel(rounds, each):
    """A hand that winds a thread, round after round, in front of the heart."""
    keys = []
    for step in range(rounds * 4 + 1):
        x, y = ((0.0, 1.0), (1.0, 0.0), (0.0, -1.0), (-1.0, 0.0))[step % 4]
        keys.append((step * each // 4, (-0.08 + 0.085 * x, 1.24 + 0.075 * y, -0.40 - 0.03 * x)))
    return keys


## Winds the threads that run from their heart to everybody else, and looks from one to the next: 5 seconds.
WEAVE = Keyed(300, STAFF | {
    "hips": [(0, by(-0.012, 0, 0)), (150, by(0.016, -0.008, 0)), (300, by(-0.012, 0, 0))],
    "chest": [(0, (-3, 7, 1)), (150, (-4, -7, -1)), (300, (-3, 7, 1))],
    "head": [(0, (-13, 14, 3)), (70, (-11, 18, 3)), (110, (-20, 0, 0)), (170, (-11, -20, -3)), (220, (-12, -16, -3)), (260, (-20, 0, 0)), (300, (-13, 14, 3))],
    "left": _reel(5, 60), "left_aim": [(0, (0.80, 0.25, -0.55))], "left_flat": [(0, (0.20, 0.55, 0.80))], "elbow_l": [(0, (-0.85, -0.45, 0.20))], "left_curl": [(0, 0.55)],
})

MOVES = {"read": READ, "write": WRITE, "weave": WEAVE}
