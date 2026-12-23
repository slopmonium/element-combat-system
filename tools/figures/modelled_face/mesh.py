"""Turns a modelled face into a Blender mesh, with a shape key for each expression."""
import bpy
import numpy as np

from kit.axes import to_blender
from kit.body.model import NO_FACE
from modelled_face.expression import EXPRESSIONS
from modelled_face.face import Face

NAME = "Face"
SKIN = 0.8 ## FigurePaint in the game: all of a face is lit like skin
LAYER = "Color"


def build(place, name=NAME):
    """[place] brings points from the chin to where the head is."""
    face = Face()
    calm = face.shaped()
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(to_blender(place(calm.points)).tolist(), [], calm.faces)
    corners = np.concatenate([np.array(each) for each in calm.faces])
    paint = mesh.color_attributes.new(LAYER, "FLOAT_COLOR", "CORNER")
    paint.data.foreach_set("color", np.column_stack([calm.colors, np.full(len(calm.colors), SKIN)])[corners].ravel())
    mesh.color_attributes.active_color = paint
    # No drawn face may be laid on this one. Beside the picture there is room for how wide the
    # ink line is, which outline_with_face.gdshader in the game reads.
    beside = np.column_stack([np.full(len(calm.ink), NO_FACE[0]), NO_FACE[1] - 1 + calm.ink])
    mesh.uv_layers.new(name="face").data.foreach_set("uv", beside[corners].ravel())
    mesh.materials.append(_material())
    mesh.polygons.foreach_set("use_smooth", [True] * len(calm.faces))
    if hasattr(mesh, "use_auto_smooth"): # needed before Blender 4.1
        mesh.use_auto_smooth = True
    mesh.normals_split_custom_set(to_blender(calm.normals)[corners].tolist())
    model = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(model)
    model.shape_key_add(name="Basis")
    for title, expression in EXPRESSIONS.items():
        key = model.shape_key_add(name=title, from_mix=False)
        key.data.foreach_set("co", to_blender(place(face.shaped(expression).points)).ravel())
        key.value = 0.0
    return model


def _material():
    """Shows the painted colours in Blender."""
    material = bpy.data.materials.get("face paint") or bpy.data.materials.new("face paint")
    material.use_nodes, material.use_backface_culling = True, True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    surface = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    if not surface.inputs["Base Color"].is_linked:
        painted, linear = nodes.new("ShaderNodeVertexColor"), nodes.new("ShaderNodeGamma")
        painted.layer_name, linear.inputs[1].default_value = LAYER, 2.2
        links.new(painted.outputs["Color"], linear.inputs[0])
        links.new(linear.outputs[0], surface.inputs["Base Color"])
    return material
