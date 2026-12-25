"""What Blender does for a statue: thins its skin out, keeps it as a file, writes it out for the
game and takes pictures of it."""
import math

import bmesh
import bpy
import numpy as np

import skin

SHARES = "Shares" ## the colours of the points: how much of the second and third tone, shade, and the fourth tone


def _turned(points):
    """From the game's axes to Blender's."""
    return np.stack([points[:, 0], -points[:, 2], points[:, 1]], axis=1)


def _back(points):
    return np.stack([points[:, 0], points[:, 2], -points[:, 1]], axis=1)


def carve(name, statue):
    """[statue] has a [volume], the size of a [cell], how many [triangles] may be left, and how far its
    creases [reach]."""
    points, faces = skin.drawn(statue.volume, statue.cell)
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(_turned(points).tolist(), [], faces.tolist())
    mesh.validate()
    thing = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(thing)
    bpy.context.view_layer.objects.active = thing
    fewer = thing.modifiers.new("Fewer", "DECIMATE")
    fewer.ratio = min(1.0, statue.triangles / (2 * len(faces)))
    fewer.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier=fewer.name)
    _without_slivers(thing.data, statue.cell)
    thing.data = _finished(thing.data, statue)
    return thing


def _without_slivers(mesh, cell):
    """Triangles without a face to speak of, which thinning leaves here and there."""
    whole = bmesh.new()
    whole.from_mesh(mesh)
    bmesh.ops.dissolve_degenerate(whole, dist=cell * 0.12, edges=whole.edges)
    bmesh.ops.triangulate(whole, faces=[face for face in whole.faces if len(face.verts) > 3])
    whole.to_mesh(mesh)
    whole.free()


def _finished(thinned, statue):
    """Light and tones come from the volume itself, so that few triangles look like many. They go onto a
    new mesh without triangles that are there twice. Writing it for the game would drop those, and then
    each normal after them would belong to the wrong corner: that shows as dark flakes."""
    points = np.empty(len(thinned.vertices) * 3)
    thinned.vertices.foreach_get("co", points)
    points = skin.settled(statue.volume, _back(points.reshape(-1, 3)), statue.cell)
    mesh = bpy.data.meshes.new(thinned.name)
    mesh.from_pydata(_turned(points).tolist(), [], [tuple(face.vertices) for face in thinned.polygons])
    mesh.validate()
    ways = skin.slope(statue.volume, points, statue.cell * 0.8)
    tones = statue.volume.seen(points, 4 * statue.cell)[1]
    dark = skin.shade(statue.volume, points, ways, statue.reach)
    shares = mesh.color_attributes.new(SHARES, "FLOAT_COLOR", "POINT")
    shares.data.foreach_set("color", np.column_stack([tones[:, 1], tones[:, 2], dark, tones[:, 3]]).ravel())
    mesh.color_attributes.active_color = shares
    mesh.color_attributes.render_color_index = 0
    mesh.polygons.foreach_set("use_smooth", np.ones(len(mesh.polygons), bool))
    mesh.use_auto_smooth = True
    mesh.auto_smooth_angle = math.pi # or each side of a fold gets a normal of its own, and one of them is wrong
    mesh.normals_split_custom_set_from_vertices(_turned(ways).tolist())
    mesh.materials.append(_material())
    mesh.update()
    return mesh


def _material():
    """Only for looking at it here."""
    material = bpy.data.materials.new("Stone")
    material.use_nodes = True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    paint = nodes.new("ShaderNodeVertexColor")
    paint.layer_name = SHARES
    parts = nodes.new("ShaderNodeSeparateColor")
    links.new(paint.outputs[0], parts.inputs[0])
    last = None
    for share, tone in ((None, (0.50, 0.40, 0.34, 1)), (0, (0.33, 0.23, 0.28, 1)), (1, (0.62, 0.36, 0.08, 1)), (2, (0.09, 0.06, 0.08, 1))):
        if share is None:
            last = tone
            continue
        mix = nodes.new("ShaderNodeMixRGB")
        links.new(parts.outputs[share], mix.inputs[0])
        if isinstance(last, tuple):
            mix.inputs[1].default_value = last
        else:
            links.new(last, mix.inputs[1])
        mix.inputs[2].default_value = tone
        last = mix.outputs[0]
    shader = nodes["Principled BSDF"]
    shader.inputs["Roughness"].default_value = 0.9
    links.new(last, shader.inputs["Base Color"])
    return material


def write(thing, blend, glb):
    bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
    bpy.ops.object.select_all(action="DESELECT")
    thing.select_set(True)
    bpy.ops.export_scene.gltf(filepath=glb, use_selection=True, export_yup=True, export_materials="NONE", export_colors=True, export_texcoords=False, export_animations=False)


def picture(thing, path, sides, close=None, wide=520):
    """Puts views from several [sides] next to each other: degrees around it and above it. [close] is
    a place in the game's axes and how much around it to show."""
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples, scene.cycles.use_denoising = 12, False
    scene.render.resolution_x, scene.render.resolution_y = wide, wide
    scene.world = scene.world or bpy.data.worlds.new("World")
    scene.world.use_nodes = True
    scene.world.node_tree.nodes["Background"].inputs[0].default_value = (0.42, 0.50, 0.66, 1)
    scene.view_settings.view_transform = "Standard"
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy, sun.rotation_euler = 3.2, (math.radians(48), 0, math.radians(35))
    lens = bpy.data.objects.new("Lens", bpy.data.cameras.new("Lens"))
    lens.data.type = "ORTHO"
    for new in (sun, lens):
        scene.collection.objects.link(new)
    scene.camera = lens
    corners = np.array([thing.matrix_world @ vertex.co for vertex in thing.data.vertices])
    middle, size = (corners.min(axis=0) + corners.max(axis=0)) / 2, np.linalg.norm(corners.max(axis=0) - corners.min(axis=0))
    lens.data.clip_end = size * 4
    if close:
        middle = _turned(np.array([close[:3]]))[0]
    strips = []
    for around, above in sides:
        a, b = math.radians(around), math.radians(above)
        away = np.array([math.sin(a) * math.cos(b), -math.cos(a) * math.cos(b), math.sin(b)])
        right, up = np.array([math.cos(a), math.sin(a), 0]), np.cross(away, [math.cos(a), math.sin(a), 0])
        flat = np.stack([(corners - middle) @ right, (corners - middle) @ up])
        lens.data.ortho_scale = close[3] if close else 1.06 * 2 * np.abs(flat).max()
        lens.location, lens.rotation_euler = middle + away * size * 1.5, (math.radians(90) - b, 0, a)
        scene.render.filepath = path + ".part.png"
        bpy.ops.render.render(write_still=True)
        shot = bpy.data.images.load(scene.render.filepath)
        strips.append(np.array(shot.pixels[:]).reshape(wide, wide, 4))
        bpy.data.images.remove(shot)
    whole = bpy.data.images.new("Whole", wide * len(sides), wide)
    whole.pixels = np.concatenate(strips, axis=1).ravel()
    whole.filepath_raw, whole.file_format = path, "PNG"
    whole.save()
