class_name Meadow
extends Node3D
## Grass and wildflowers around the court, with a few tufts pushing up through the paving.
##
## It is planted in beds, so that what is out of sight costs nothing. Beds far from the camera
## show plainer tufts.

const TUFTS := 5200
const FLOWERS := 420
## Planted only when lush foliage is asked for.
const EXTRA_TUFTS := 13000
const EXTRA_FLOWERS := 900
const SEED := 5
## Beds lie side by side around the island, like slices of a cake, with as many plants in each.
const BEDS := 12
## Where a bed changes to plain tufts, from the camera to its middle. Its near end is about
## eight metres closer.
const PLAIN_FROM := 20.0
const HYSTERESIS := 1.0

var _chance := RandomNumberGenerator.new()
var _material := WorldMaterial.grass()
var _island: IslandShape
var _planted: Array[MultiMeshInstance3D] = []
var _extra: Array[MultiMeshInstance3D] = []


func plant(island: IslandShape) -> void:
	_island = island
	_planted = _lay_out(ReadyMade.take("meadow_in_beds", _sow.bind(SEED, TUFTS, FLOWERS, 1.0)) as MultiMesh)


func show_foliage(foliage: GraphicsQuality.Foliage) -> void:
	const SHARES: PackedFloat32Array = [0.2, 0.5, 1.0, 1.0]
	for bed in _planted:
		bed.multimesh.visible_instance_count = roundi(bed.multimesh.instance_count * SHARES[foliage])
	var is_lush := foliage == GraphicsQuality.Foliage.LUSH
	if is_lush and _extra.is_empty():
		_extra = _lay_out(_sow(SEED + 1, EXTRA_TUFTS, EXTRA_FLOWERS, 0.85))
	for bed in _extra:
		bed.visible = is_lush


## Divides what was sown into beds, each once with curved and once with plain tufts.
func _lay_out(sown: MultiMesh) -> Array[MultiMeshInstance3D]:
	var plain := _tuft(1)
	var numbers := sown.buffer
	var beds: Array[MultiMeshInstance3D] = []
	for bed in BEDS:
		var part := numbers.slice(
			_first_of(bed, sown.instance_count) * Crowd.NUMBERS_EACH,
			_first_of(bed + 1, sown.instance_count) * Crowd.NUMBERS_EACH,
		)
		var near := _bed(Crowd.of(sown.mesh, part))
		near.visibility_range_end = PLAIN_FROM
		near.visibility_range_end_margin = HYSTERESIS
		var far := _bed(Crowd.of(plain, part))
		far.visibility_range_begin = PLAIN_FROM
		far.visibility_range_begin_margin = HYSTERESIS
		beds.append_array([near, far])
	return beds


func _bed(plants: MultiMesh) -> MultiMeshInstance3D:
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = plants
	instance.material_override = _material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(instance)
	return instance


static func _first_of(bed: int, plants: int) -> int:
	return bed * plants / BEDS


## The same blades each time, so that a bed keeps its look when it changes.
static func _tuft(bends: int) -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	return GrassTuft.build(chance, bends)


## Bed after bed, the plants of each in no order.
func _sow(seed: int, tufts: int, flowers: int, height: float) -> MultiMesh:
	_chance.seed = seed
	var plants: Array[Plant] = []
	while plants.size() < tufts + flowers:
		var is_flower := plants.size() >= tufts
		var angle := _chance.randf() * TAU
		var away := _island.edge(angle) * sqrt(_chance.randf_range(0.2, 0.97))
		var flat := Vector2.from_angle(angle) * away
		var ring := Court.ring_distance(flat)
		if ring < Court.APOTHEM + 0.75 and not _grows_in_court(ring, is_flower):
			continue
		var in_court := ring < Court.APOTHEM + 0.3
		var ground := 0.0 if in_court else _island.height(flat)
		var size := (_chance.randf_range(0.3, 0.55) if in_court else _chance.randf_range(0.7, 1.35)) * height
		var plant := Plant.new()
		plant.angle = angle
		plant.place = Transform3D(Basis(Vector3.UP, _chance.randf() * TAU).scaled(Vector3(size, size * _chance.randf_range(0.8, 1.25), size)), Vector3(flat.x, ground, flat.y))
		plant.kind = Color(_chance.randf(), 1.0 if is_flower else 0.0, 0.0, 0.0)
		plants.append(plant)
	plants.sort_custom(func(one: Plant, other: Plant) -> bool: return one.angle < other.angle)
	for bed in BEDS:
		_shuffle(plants, _first_of(bed, plants.size()), _first_of(bed + 1, plants.size()))
	var crowd := Crowd.new(_tuft(2))
	for plant in plants:
		crowd.add(plant.place, plant.kind)
	return crowd.gather()


## Mixes flowers in among the grass of a bed, so that thinning takes some of both.
func _shuffle(plants: Array[Plant], first: int, end: int) -> void:
	for index in range(first, end):
		var other := _chance.randi_range(index, end - 1)
		var plant := plants[index]
		plants[index] = plants[other]
		plants[other] = plant


## Only near the walls, and rarely.
func _grows_in_court(ring: float, is_flower: bool) -> bool:
	return not is_flower and ring < Court.APOTHEM and _chance.randf() < 0.5 * pow(smoothstep(0.68, 1.0, ring / Court.APOTHEM), 3.0)


class Plant:
	var angle: float
	var place: Transform3D
	## As grass.gdshader reads it.
	var kind: Color
