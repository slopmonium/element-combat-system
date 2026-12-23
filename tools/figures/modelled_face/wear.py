"""Puts a modelled face on the figure of the open file, and hands both to the game."""
import os

import bpy
import numpy as np

from kit.body import standard
from kit.body.skin import HEAD
from kit.output.export import FRONTS, MOVES, _about_moves
from kit.output.paints import painted
from kit.parts.head import placed
from kit.rig import record
from kit.shapes.form import Form
from modelled_face import mesh

ENDING = "_head"


def put_on():
    rig = record.rig()
    model, body = record.model(rig), record.body(rig)
    old = _face(rig)
    if old:
        data = old.data
        bpy.data.objects.remove(old)
        bpy.data.meshes.remove(data)

    def place(points):
        moved = placed(Form().add(points, [], [])).points + np.array(standard.origins(body.bulk)["head"])
        return body.reshape(moved, HEAD(moved), [])
    face = mesh.build(place, model.name + ENDING)
    face.vertex_groups.new(name="head").add(list(range(len(face.data.vertices))), 1.0, "REPLACE")
    face.parent = rig
    face.modifiers.new("Skeleton", "ARMATURE").object = rig
    return face


def export(path, project):
    """As kit/output/export.py does it, with shape keys and a second mesh."""
    rig, face = record.rig(), _face(record.rig())
    turned, own = rig.rotation_euler.z, {name: rig[name] for name in rig.keys()}
    os.makedirs(path.parent, exist_ok=True)
    with painted(project.paint(), record.model(rig)) as body:
        rig[MOVES] = _about_moves()
        for name in own:
            del rig[name]
        rig.rotation_euler.z = FRONTS[project.front]
        bpy.ops.object.select_all(action="DESELECT")
        for thing in (rig, body, face):
            thing.select_set(True)
        try:
            bpy.ops.export_scene.gltf(
                filepath=str(path), export_format="GLB", use_selection=True, export_yup=True, export_def_bones=True, export_extras=True,
                export_animation_mode="ACTIONS", export_force_sampling=True, export_optimize_animation_size=True, export_anim_single_armature=True,
                export_colors=True, export_cameras=False, export_lights=False,
                export_morph=True, export_morph_normal=False, export_morph_animation=False)
        finally:
            rig.rotation_euler.z = turned
            del rig[MOVES]
            for name, value in own.items():
                rig[name] = value


def _face(rig):
    return next((thing for thing in rig.children if thing.type == "MESH" and thing.name.endswith(ENDING)), None)
