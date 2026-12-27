"""Moves for whoever loses their shell in a fight, see Character.shell. Without it they stand another way, so REST in
those moves is another pose: `ready_bare` instead of `ready`. The game looks for `walk_bare` instead of `walk` and so on."""
from dataclasses import replace

from kit.moves.poses import REST, Keyed, Offset, by, value_of

BARE = "_bare"


def bared(ready, keyed):
    """The move with REST and by() meaning the first pose of [ready], also for the parts that it leaves out."""
    rest = {part: keys[0][1] for part, keys in ready.keys.items()}

    def meant(part, value):
        return tuple(float(each) for each in value_of(value, rest[part])) if part in rest and (value is REST or isinstance(value, Offset)) and isinstance(rest[part], tuple) else rest[part] if value is REST and part in rest else value

    keys = {part: [(key[0], meant(part, key[1]), *key[2:]) for key in keys] for part, keys in keyed.keys.items()}
    return replace(keyed, keys={part: [(0, value)] for part, value in rest.items() if part not in keys} | keys)


def spread(keyed, factor):
    """The same with the feet further apart, for those with wide hips."""
    def wider(part, value):
        return (value[0] * factor, *value[1:]) if part.startswith("ball_") and isinstance(value, tuple) else value
    return replace(keyed, keys={part: [(key[0], wider(part, key[1]), *key[2:]) for key in keys] for part, keys in keyed.keys.items()})


def stepping_up():
    """Onto something low, for whoever never climbs higher. The arms stay where they are."""
    return Keyed(36, main=[0, 6, 14, 22, 28, 36], keys={
        "hips": [(0, REST), (6, by(0, -0.050, -0.020)), (16, by(0, 0.030, -0.050)), (24, by(0, 0.010, -0.030)), (36, REST)],
        "chest": [(0, REST), (8, by(-10, 0, 0)), (18, by(-12, 0, 0)), (36, REST)],
        "ball_l": [(0, REST), (4, REST), (12, by(0, 0.200, -0.040)), (20, REST), (36, REST)], "sole_l": [(0, REST), (12, by(12, 0, 0)), (20, REST)],
        "ball_r": [(0, REST), (14, REST), (22, by(0, 0.180, -0.040)), (30, REST), (36, REST)], "sole_r": [(0, REST), (12, by(-20, 0, 0)), (22, by(8, 0, 0)), (30, REST)],
    })


def titled(moves):
    """The moves of the bare one under the names that the game looks for."""
    return {title + BARE: move for title, move in moves.items()}
