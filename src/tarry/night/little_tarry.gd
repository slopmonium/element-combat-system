class_name LittleTarry
extends Node3D
## The town as it was on the evening before, whole and small, with every lamp lit. It is made
## from the same shapes as the large one.

signal lamp_put_out

const SCALE := 1.0 / 35.0
const WHOLE: PackedStringArray = ["Terraces", "Houses", "TownGate", "LamplighterHouse", "MeasurerHouse", "Graveyard", "Fountain", "Ropewalk", "Schoolyard", "Inn", "LampPosts", "HalfChurch", "Trees", "Thicket"]
## The rounds of whoever puts out the lamps, street by street, the last one at home.
const ROUNDS: Array[PackedInt32Array] = [[0, 1], [7, 8, 9, 10], [13, 15], [16, 18], [14, 17, 3], [2, 4, 5, 6, 11, 12]]
const HOME := Vector3(6.15, 12.7, 37.55)
const ROUND_TIME := 1.15

var _rounds: Array[MeshInstance3D] = []
var _windows: Array[GeometryInstance3D] = []
var _cobbles: ShaderMaterial = TarryMaterial.cobble().duplicate()


## Copies what stands in [param town]. Call once, when everything there is built.
func build(town: Node3D) -> void:
	_cobbles.set_shader_parameter(&"model", 1.0 / SCALE)
	for title in WHOLE:
		var original: Node3D = town.get_node(NodePath(title))
		_copy(original, func(shape: Node3D) -> Transform3D: return town.global_transform.affine_inverse() * shape.global_transform)
	_mend(town)
	_add(ReadyMade.take("tarry_little_turf", LittleGround.turf), TarryMaterial.turf(), Transform3D.IDENTITY)
	_add(ReadyMade.take("tarry_little_rim", LittleGround.rim), TarryMaterial.built(), Transform3D.IDENTITY)
	_add(ReadyMade.take("tarry_little_paving", LittleGround.paving), TarryMaterial.cobble(), Transform3D(Basis.IDENTITY, Vector3(0, 0, -44)))
	for posts in ROUNDS:
		_rounds.append(_lamps(posts))
	_rounds.append(_lamp_at([HOME]))


## What flew off or sank is back where it belongs.
func _mend(town: Node3D) -> void:
	var raised := town.global_transform.affine_inverse().translated(Vector3.UP * Hollow.DEPTH)
	_copy(town.get_node(^"LongTable"), func(shape: Node3D) -> Transform3D: return raised * shape.global_transform)
	_copy(town.get_node(^"Hung/HungChurch"), func(_shape: Node3D) -> Transform3D: return Transform3D(Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.BACK, PI), Vector3(31, 6.0, -45)))
	_copy(town.get_node(^"Hung/HungHouse"), func(_shape: Node3D) -> Transform3D: return Transform3D(Basis(Vector3.UP, 0.4), Vector3(-25, 0.0, -58)))


## Everything seen of one part of the town, except for its grass, which is too fine.
## [param place] says where in the town each piece of it stands.
func _copy(original: Node3D, place: Callable) -> void:
	for shape: GeometryInstance3D in original.find_children("*", "GeometryInstance3D", true, false):
		if shape.material_override == TarryMaterial.sod() or shape.material_override == null:
			continue
		var small := shape.duplicate() as GeometryInstance3D
		_place(small, place.call(shape))
		if shape.material_override == Structure.shine():
			_windows.append(small)


func _add(mesh: Mesh, material: Material, at: Transform3D) -> void:
	var small := MeshInstance3D.new()
	small.mesh = mesh
	small.material_override = material
	_place(small, at)


func _place(small: GeometryInstance3D, at: Transform3D) -> void:
	if small.material_override == TarryMaterial.cobble():
		small.material_override = _cobbles
	small.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	small.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	small.transform = Transform3D(Basis.from_scale(Vector3.ONE * SCALE), Vector3.ZERO) * at
	add_child(small)


func _lamps(posts: PackedInt32Array) -> MeshInstance3D:
	var places: Array[Vector3] = []
	for index in posts:
		var post := LampPosts.PLACES[index]
		var out := Basis(Vector3.UP, deg_to_rad(-post.w)) * Vector3(0, 3.0, -0.68)
		places.append(Vector3(post.x, post.y, post.z) + out)
	return _lamp_at(places)


func _lamp_at(places: Array[Vector3]) -> MeshInstance3D:
	var part := PartMesh.new()
	for place in places:
		part.ball(0.85, TarryPaint.WINDOW_LIGHT.lightened(0.3), place)
	var lights := part.build(Structure.shine())
	lights.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lights.scale = Vector3.ONE * SCALE
	add_child(lights)
	return lights


## Somebody goes round and puts out the lamps. Awaitable.
func put_out_the_lamps() -> void:
	for index in _rounds.size():
		var is_last := index == _rounds.size() - 1
		await get_tree().create_timer(ROUND_TIME * (2.4 if is_last else 1.0), false).timeout
		_rounds[index].hide()
		lamp_put_out.emit()
		# People go to bed as the light passes.
		for window in _windows.size():
			if window * (_rounds.size() - 1) / maxi(_windows.size(), 1) == index:
				_windows[window].hide()
