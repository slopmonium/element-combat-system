"""Writes the figure in a .blend file for the game:

    blender -b art/figures/verity.blend -P tools/figures/export.py -- assets/figures/verity.glb

The file holds one skeleton, one mesh on it, and an action for each move. The game paints with
one material and vertex colours, so the colours of the materials, the painted shade and the
kinds of surfaces are put into those on a copy. See FigurePaint in the game. What the game has
to know about moves goes along as "moves" on the skeleton: "blows", "stride" and "loop"."""
import math
import os
import sys

import bpy
import numpy as np

SHADE, PAINT, MOVES, BLOW = "shade", "Color", "moves", "blow"


def export(path):
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    model = next(o for o in rig.children if o.type == "MESH")
    painted = _painted_copy(model)
    rig[MOVES] = _about_moves()
    was = rig.rotation_euler.z
    rig.rotation_euler.z = math.pi # Blender's front view shows a figure's face, the game's figures look ahead
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    painted.select_set(True)
    try:
        bpy.ops.export_scene.gltf(
            filepath=os.path.abspath(path), export_format="GLB", use_selection=True, export_yup=True, export_def_bones=True, export_extras=True,
            export_animation_mode="ACTIONS", export_force_sampling=True, export_optimize_animation_size=True, export_anim_single_armature=True,
            export_colors=True, export_morph=False, export_cameras=False, export_lights=False)
    finally:
        rig.rotation_euler.z = was
        del rig[MOVES]
        mesh = painted.data
        bpy.data.objects.remove(painted)
        bpy.data.meshes.remove(mesh)


def _about_moves():
    """Seconds and metres, by the name of the action."""
    fps = bpy.context.scene.render.fps / bpy.context.scene.render.fps_base
    result = {}
    for action in bpy.data.actions:
        about = {"loop": bool(action.get("loop", False))}
        blows = sorted(marker.frame / fps for marker in action.pose_markers if marker.name == BLOW)
        if blows:
            about["blows"] = blows
        if "stride" in action:
            about["stride"] = float(action["stride"])
        result[action.name] = about
    return result


def _painted_copy(model):
    copy = model.copy()
    copy.data = mesh = model.data.copy()
    bpy.context.scene.collection.objects.link(copy)
    paints = np.array([(*material["paint"], material["kind"]) for material in mesh.materials])
    corners = np.zeros(len(mesh.loops), int)
    mesh.loops.foreach_get("vertex_index", corners)
    shade = np.zeros(len(mesh.vertices))
    mesh.attributes[SHADE].data.foreach_get("value", shade)
    kinds = np.zeros(len(mesh.polygons), int)
    mesh.polygons.foreach_get("material_index", kinds)
    sizes = np.zeros(len(mesh.polygons), int)
    mesh.polygons.foreach_get("loop_total", sizes)
    colors = paints[np.repeat(kinds, sizes)]
    colors[:, :3] = np.clip(colors[:, :3] * shade[corners][:, None], 0, 1)
    layer = mesh.color_attributes.new(PAINT, "FLOAT_COLOR", "CORNER")
    layer.data.foreach_set("color", colors.ravel())
    mesh.color_attributes.active_color = layer
    mesh.color_attributes.render_color_index = mesh.color_attributes.find(PAINT)
    # One surface, so that the game draws the figure in one go.
    mesh.polygons.foreach_set("material_index", np.zeros(len(mesh.polygons), int))
    while len(mesh.materials) > 1:
        mesh.materials.pop()
    mesh.materials[0] = bpy.data.materials.get("figure") or bpy.data.materials.new("figure")
    return copy


if __name__ == "__main__" and "--" in sys.argv:
    export(sys.argv[sys.argv.index("--") + 1])
