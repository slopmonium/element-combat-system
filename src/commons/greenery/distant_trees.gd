class_name DistantTrees
extends Node3D
## All groves of a land as one sees them from afar: simple trees, drawn all at once, so that
## a land costs two draw calls however many groves it has. Every tree knows the middle of its
## grove, and the shaders leave it out while the camera is near enough to that for the [Grove]
## itself to be seen. Has to stay where the world begins.

## Fewer clumps than nearby, each larger.
const CLUMPS := 13
const SIZE := 1.75
## How thick a trunk of size 1 is, at the root and where the leaves begin.
const THICK := Vector2(0.4, 0.16)
const ROOT := 0.3

var _materials: Array[ShaderMaterial] = []


## [param groves] are the copses by their middles. [param title] names them for [ReadyMade].
func _init(title: String, groves: Dictionary[Vector3, Copse], leaves: ShaderMaterial, bark: ShaderMaterial) -> void:
	_materials = [leaves, bark]
	var room := _room(groves)
	var canopy := Canopy.show(ReadyMade.take(title + "_canopy", _hang_leaves.bind(groves)), leaves)
	var trunks := MultiMeshInstance3D.new()
	trunks.multimesh = ReadyMade.take(title + "_trunks", _raise_trunks.bind(groves))
	trunks.material_override = bark
	for shape: MultiMeshInstance3D in [canopy, trunks]:
		shape.custom_aabb = room
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shape)


## They step aside where a grove has come into view for certain, so no grove is ever missing.
func show_distance(distance: GraphicsQuality.ViewDistance) -> void:
	for material in _materials:
		material.set_shader_parameter(&"steps_aside", Grove.REACH[distance] - Grove.MARGIN)


## From where the distance to a grove is measured, as the engine does it for the grove itself.
static func eye_mark(middle: Vector3, copse: Copse) -> Vector3:
	return middle + copse.bounds().get_center()


static func _hang_leaves(groves: Dictionary[Vector3, Copse]) -> MultiMesh:
	var leaves := Canopy.crowd()
	for middle in groves:
		var mark := eye_mark(middle, groves[middle])
		groves[middle].grow(func(growth: TreeGrowth, _wood: PartMesh, place: Transform3D) -> void:
			var size := place.basis.get_scale().x
			growth.clothe(CLUMPS, func(at: Vector3, wide: float, outward: Vector3, light: float) -> void:
				Canopy.add_distant(leaves, middle + place * at, wide * size, outward, light, BlossomTree.GIVE * at.y * at.y * size, mark), SIZE))
	return leaves.gather()


## Only trunks, up to where the leaves begin.
static func _raise_trunks(groves: Dictionary[Vector3, Copse]) -> MultiMesh:
	var trunk := PartMesh.new().sweep([Vector3.ZERO, Vector3.UP], [THICK.x, THICK.y], TreeGrowth.BARK, Vector3.BACK, 1.0, 4)
	var trunks := Crowd.new(trunk.mesh())
	for middle in groves:
		var mark := eye_mark(middle, groves[middle])
		groves[middle].grow(func(growth: TreeGrowth, _wood: PartMesh, place: Transform3D) -> void:
			var crown := growth.masses[0]
			var root := Vector3.DOWN * ROOT
			var along := Vector3(crown.x, crown.y - 0.6, crown.z) - root
			trunks.add(Transform3D(Basis.IDENTITY, middle) * place * Transform3D(Basis(Vector3.RIGHT, along, Vector3.BACK), root), Color(mark.x, mark.y, mark.z)))
	return trunks.gather()


static func _room(groves: Dictionary[Vector3, Copse]) -> AABB:
	var room := AABB()
	for middle in groves:
		var bounds := groves[middle].bounds()
		bounds.position += middle
		room = room.merge(bounds) if room.has_volume() else bounds
	return room
