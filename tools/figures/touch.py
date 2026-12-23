"""Tells which parts of a figure go through each other in its moves:

    blender -b art/figures/verity.blend -P tools/figures/touch.py -- [move ...]

This looks at the real, bent surfaces in every frame, not at stand-ins. Cloth and hair do not
count, as they swing by themselves in the game. Hands may touch the weapon and each other."""
import sys

import bpy
import numpy as np
from mathutils.bvhtree import BVHTree

PARTS = {"fingers": "hand", "tips": "hand", "thumb": "hand", "fore": "forearm", "roll": "forearm", "arm": "upper arm", "shoulder": "pauldron", "leg": "thigh", "foot": "shin", "toes": "shin", "item": "weapon", "neck": "head", "torso": "trunk", "waist": "trunk", "hips": "trunk"}
CLOTH = ("cape", "skirt", "hair")


def look(rig, model, action):
    """Pairs of parts that touch, each with how many of its triangles do, by frame."""
    parts = _parts(model)
    pairs = [pair for pair in _pairs() if pair[0] in parts and pair[1] in parts]
    rig.animation_data.action = action
    found = {}
    for frame in range(int(action.frame_range[0]), int(action.frame_range[1]) + 1):
        bpy.context.scene.frame_set(frame)
        shown = model.evaluated_get(bpy.context.evaluated_depsgraph_get())
        mesh = shown.to_mesh()
        places = np.empty(len(mesh.vertices) * 3)
        mesh.vertices.foreach_get("co", places)
        shown.to_mesh_clear()
        places = [tuple(place) for place in places.reshape(-1, 3)]
        trees = {part: BVHTree.FromPolygons(places, faces, epsilon=0.0) for part, faces in parts.items()}
        for pair in pairs:
            touching = len(trees[pair[0]].overlap(trees[pair[1]]))
            if touching:
                found.setdefault(pair, {})[frame] = touching
    return found


def told(found):
    lines = [f"{a} and {b} in {_spans(frames)} (most in {max(frames, key=frames.get)}: {max(frames.values())})" for (a, b), frames in found.items()]
    return "; ".join(lines) or "clear"


def _parts(model):
    """The faces of each part, by the bone that holds them most."""
    names = [group.name for group in model.vertex_groups]
    owner = [names[max(vertex.groups, key=lambda each: each.weight).group] for vertex in model.data.vertices]
    result = {}
    for face in model.data.polygons:
        first, _, rest = owner[face.vertices[0]].partition("_")
        if first not in CLOTH:
            result.setdefault(f"{PARTS.get(first, first)} {rest}".strip(), []).append(tuple(face.vertices))
    return result


def _pairs():
    middle = ("trunk", "head")
    result = [("weapon r", part) for part in (*middle, *(f"{part} {side}" for part in ("upper arm", "forearm", "pauldron", "thigh", "shin") for side in "lr"))]
    for own, other in (("l", "r"), ("r", "l")):
        for part in (f"forearm {own}", f"hand {own}"):
            result += [(part, thing) for thing in (*middle, f"upper arm {other}", f"pauldron {other}")]
    return result + [("forearm l", "forearm r"), ("hand l", "forearm r"), ("hand r", "forearm l")]


def _spans(frames):
    result = []
    for frame in sorted(frames):
        if result and frame == result[-1][1] + 1:
            result[-1][1] = frame
        else:
            result.append([frame, frame])
    return ", ".join(f"{first}-{last}" if last > first else str(first) for first, last in result)


if __name__ == "__main__" and "--" in sys.argv:
    skeleton = next(thing for thing in bpy.data.objects if thing.type == "ARMATURE")
    figure = next(thing for thing in skeleton.children if thing.type == "MESH")
    for title in sys.argv[sys.argv.index("--") + 1:] or [action.name for action in bpy.data.actions]:
        print(f"{title}: {told(look(skeleton, figure, bpy.data.actions[title]))}")
