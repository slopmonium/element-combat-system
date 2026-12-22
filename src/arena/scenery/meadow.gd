class_name Meadow
extends Node3D
## Grass and wildflowers around the court, with a few tufts pushing up through the paving.

const TUFTS := 5200
const FLOWERS := 420
## Planted only when lush foliage is asked for.
const EXTRA_TUFTS := 13000
const EXTRA_FLOWERS := 900
const SEED := 5

var _chance := RandomNumberGenerator.new()
var _island: IslandShape
var _planted: MultiMeshInstance3D
var _extra: MultiMeshInstance3D


func plant(island: IslandShape) -> void:
	_chance.seed = SEED
	_island = island
	_planted = _sow(TUFTS, FLOWERS, 1.0)


func show_foliage(foliage: GraphicsQuality.Foliage) -> void:
	const SHARES: PackedFloat32Array = [0.2, 0.5, 1.0, 1.0]
	_planted.multimesh.visible_instance_count = roundi(_planted.multimesh.instance_count * SHARES[foliage])
	var is_lush := foliage == GraphicsQuality.Foliage.LUSH
	if is_lush and _extra == null:
		_extra = _sow(EXTRA_TUFTS, EXTRA_FLOWERS, 0.85)
	if _extra:
		_extra.visible = is_lush


func _sow(tufts: int, flowers: int, height: float) -> MultiMeshInstance3D:
	var places: Array[Transform3D] = []
	var kinds: PackedColorArray = []
	while places.size() < tufts + flowers:
		var is_flower := places.size() >= tufts
		var angle := _chance.randf() * TAU
		var away := _island.edge(angle) * sqrt(_chance.randf_range(0.2, 0.97))
		var flat := Vector2.from_angle(angle) * away
		var ring := Court.ring_distance(flat)
		if ring < Court.APOTHEM + 0.75 and not _grows_in_court(ring, is_flower):
			continue
		var in_court := ring < Court.APOTHEM + 0.3
		var ground := 0.0 if in_court else _island.height(flat)
		var size := (_chance.randf_range(0.3, 0.55) if in_court else _chance.randf_range(0.7, 1.35)) * height
		var basis := Basis(Vector3.UP, _chance.randf() * TAU).scaled(Vector3(size, size * _chance.randf_range(0.8, 1.25), size))
		places.append(Transform3D(basis, Vector3(flat.x, ground, flat.y)))
		kinds.append(Color(_chance.randf(), 1.0 if is_flower else 0.0, 0.0, 0.0))
	_shuffle_together(places, kinds)
	var field := _scattered(places, kinds)
	add_child(field)
	return field


## Mixes flowers in among the grass, so that thinning takes some of both.
func _shuffle_together(places: Array[Transform3D], kinds: PackedColorArray) -> void:
	for index in places.size():
		var other := _chance.randi_range(index, places.size() - 1)
		var place := places[index]
		places[index] = places[other]
		places[other] = place
		var kind := kinds[index]
		kinds[index] = kinds[other]
		kinds[other] = kind


## Only near the walls, and rarely.
func _grows_in_court(ring: float, is_flower: bool) -> bool:
	return not is_flower and ring < Court.APOTHEM and _chance.randf() < 0.5 * pow(smoothstep(0.68, 1.0, ring / Court.APOTHEM), 3.0)


func _scattered(places: Array[Transform3D], kinds: PackedColorArray) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = _tuft()
	many.instance_count = places.size()
	for index in places.size():
		many.set_instance_transform(index, places[index])
		many.set_instance_custom_data(index, kinds[index])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = many
	instance.material_override = WorldMaterial.of(WorldMaterial.GRASS)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return instance


## Five curved blades. Red holds the height along a blade.
func _tuft() -> ArrayMesh:
	var part := PartMesh.new()
	for blade in 5:
		var angle := TAU * blade / 5.0 + _chance.randf_range(-0.4, 0.4)
		var out := Vector3(cos(angle), 0, sin(angle))
		var side := out.cross(Vector3.UP) * _chance.randf_range(0.022, 0.036)
		var tall := _chance.randf_range(0.26, 0.52)
		var foot := out * _chance.randf_range(0.02, 0.14)
		var lean := _chance.randf_range(0.08, 0.24)
		var first := part.vertices.size()
		for step in 3:
			var along := step / 2.0
			var at := foot + out * lean * along * along + Vector3.UP * tall * along
			for edge: float in ([-1.0, 1.0] if step < 2 else [0.0]):
				part.vertices.append(at + side * edge * (1.0 - along * 0.35))
				part.normals.append(Vector3.UP)
				part.colors.append(Color(along, 0, 0))
		part.indices.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2, first + 2, first + 3, first + 4])
	return part.mesh()
