"""Joins pieces into one Blender mesh: materials, painted shade, face coordinates, shading
directions and a vertex group for each joint."""
import bpy
import numpy as np

from shading import corner_normals, creases

## The side of the square on the face that the drawn face covers, and where the chin is.
FACE, CHIN_HEIGHT, HEAD_SIZE = 0.17, 0.045, 1.2
NO_FACE = (-1.0, 2.0)
SHADE = "shade"


def to_blender(points):
    """The game's figures face -Z with Y up, Blender's -Y with Z up."""
    points = np.asarray(points, float)
    return np.stack([-points[..., 0], points[..., 2], points[..., 1]], axis=-1)


def build(title, pieces, origins, palette):
    points, faces, stuff, shade, normals, groups, face_points = [], [], [], [], [], {}, []
    for piece in pieces:
        form, first = piece.form, len(np.concatenate(points)) if points else 0
        placed = form.points + np.array(origins[piece.origin])
        points.append(placed)
        faces += [tuple(first + i for i in face) for face in form.faces]
        stuff += form.stuff
        shade.append(form.shade)
        normals.append(corner_normals(form, piece.finish, piece.normals))
        face_points.append(form.points if piece.face else np.full((len(form.points), 3), np.nan))
        for joint, share in piece.follow(placed).items():
            groups.setdefault(joint, []).append((first, share))
    points, shade, normals, face_points = (np.concatenate(each) for each in (points, shade, normals, face_points))
    corners = np.concatenate([np.array(face) for face in faces])
    at_points = np.zeros_like(points)
    np.add.at(at_points, corners, normals)
    at_points /= np.maximum(np.linalg.norm(at_points, axis=1, keepdims=True), 1e-9)
    open_ = creases(points, at_points, faces)
    open_[~np.isnan(face_points[:, 0])] = 1.0 # a face stays clean
    shade = shade * (0.62 + 0.38 * np.clip(open_ * 1.15, 0, 1))

    mesh = bpy.data.meshes.new(title)
    mesh.from_pydata(to_blender(points).tolist(), [], faces)
    names = list(palette)
    for name in names:
        mesh.materials.append(_material(name, *palette[name]))
    mesh.polygons.foreach_set("material_index", [names.index(name) for name in stuff])
    mesh.polygons.foreach_set("use_smooth", [True] * len(faces))
    painted = mesh.attributes.new(SHADE, "FLOAT", "POINT")
    painted.data.foreach_set("value", shade)
    _lay_face(mesh, face_points, corners)
    mesh.use_auto_smooth = True
    mesh.normals_split_custom_set(to_blender(normals).tolist())
    mesh.validate(clean_customdata=False)
    model = bpy.data.objects.new(title, mesh)
    bpy.context.scene.collection.objects.link(model)
    for joint, parts in groups.items():
        group = model.vertex_groups.new(name=joint)
        for first, share in parts:
            for index in np.flatnonzero(share > 0.004):
                group.add([int(first + index)], float(share[index]), "REPLACE")
    return model


def _lay_face(mesh, face_points, corners):
    """Seen from the front, like HeadBuilder in the game. Behind the ears it runs on past the edge."""
    layer = mesh.uv_layers.new(name="face")
    x = face_points[:, 0] / HEAD_SIZE
    y, z = (face_points[:, 1] - CHIN_HEIGHT) / HEAD_SIZE, (face_points[:, 2] + 0.012) / HEAD_SIZE
    across = np.where(z > 0, np.sign(x + 0.0001) * (1.08 - np.abs(x / FACE)), x / FACE)
    at = np.stack([0.5 + across, y / FACE], axis=-1)
    at[np.isnan(face_points[:, 0])] = NO_FACE
    layer.data.foreach_set("uv", at[corners].ravel())


def _material(name, color, kind):
    """Shown with its painted shade. [kind] is what the game's figure shader needs to know."""
    material = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    linear = tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in color)
    material["kind"], material["paint"] = kind, color
    material.diffuse_color = (*linear, 1)
    material.use_backface_culling = True
    material.use_nodes = True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    surface = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    surface.inputs["Roughness"].default_value = 0.35 if kind == 0.4 else 0.75
    surface.inputs["Metallic"].default_value = 0.35 if kind == 0.4 else 0.0
    painted = nodes.new("ShaderNodeAttribute")
    painted.attribute_name = SHADE
    mix = nodes.new("ShaderNodeVectorMath")
    mix.operation = "SCALE"
    mix.inputs[0].default_value = linear
    links.new(painted.outputs["Fac"], mix.inputs["Scale"])
    links.new(mix.outputs[0], surface.inputs["Base Color"])
    if kind == 0.0:
        surface.inputs["Emission Color"].default_value = (*linear, 1)
        surface.inputs["Emission Strength"].default_value = 0.8
    return material
