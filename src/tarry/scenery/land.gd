class_name TarryLand
extends StaticBody3D
## The ground of the whole valley: three terraces between hills, and a bowl under the star.
## Terrace walls stand where it is steep.

const CELL := 3.0
const WEST := -141.0
const SOUTH_EAST := Vector2(141, 142)
const NORTH := -155.0
const SEED := 21

static var _noise := _make_noise()


func _ready() -> void:
	collision_layer = Structure.LAYERS
	collision_mask = 0
	var seen := MeshInstance3D.new()
	seen.mesh = ReadyMade.take("tarry_land", _build)
	seen.material_override = TarryMaterial.turf()
	seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(seen)
	var collider := CollisionShape3D.new()
	collider.shape = ReadyMade.take("tarry_land_solid", func() -> Shape3D: return _build().create_trimesh_shape())
	add_child(collider)


static func height(at: Vector2) -> float:
	var bowl := _bowl(at)
	var town := _town(at)
	var outside := maxf(TownPlan.MIDDLE_FIELD.position.x - at.x, at.x - TownPlan.MIDDLE_FIELD.end.x)
	var sharp := 1.0 if at.y > TownPlan.MIDDLE_EDGE + 2.0 else 0.0
	return lerpf(bowl, town, lerpf(sharp, smoothstep(-30.0, 2.0, at.y), smoothstep(0.0, 9.0, outside)))


## Flat under the star, then rising to the foot of the wave, and rolling fields behind it.
static func _bowl(at: Vector2) -> float:
	var away := TownPlan.from_square(at)
	var rise := smoothstep(TownPlan.SLOPE_RADIUS, 58.0, away) * 10.0
	var fields := smoothstep(66.0, 90.0, away)
	return lerpf(-0.08 + rise, 8.0 + _noise.get_noise_2dv(at * 0.9) * 9.0, fields)


static func _town(at: Vector2) -> float:
	var beside := absf(at.x) - TownPlan.UPPER_FIELD.end.x
	var sharp := 1.0 if at.y > TownPlan.UPPER_EDGE + 1.0 else 0.0
	var share := lerpf(sharp, smoothstep(8.0, 34.0, at.y), smoothstep(0.0, 9.0, beside))
	var level := lerpf(TownPlan.MIDDLE, TownPlan.UPPER, share)
	var west := TownPlan.MIDDLE_FIELD.position.x if at.y < TownPlan.UPPER_EDGE else TownPlan.UPPER_FIELD.position.x
	var from_field := maxf(maxf(west - at.x, at.x - TownPlan.UPPER_FIELD.end.x), 0.0)
	var from_road := maxf(absf(at.x) - 7.0, 0.0) * smoothstep(TownPlan.GATE_Z + 2.0, TownPlan.GATE_Z + 16.0, at.y)
	var away := maxf(from_field, from_road)
	return level + smoothstep(0.0, 46.0, away) * 17.0 + _noise.get_noise_2dv(at) * minf(away * 0.12, 3.2)


static func _is_open(at: Vector2) -> bool:
	return TownPlan.from_square(at) > TownPlan.SLOPE_RADIUS - 2.5 and not TownPlan.INN.grow(0.5).has_point(at)


func _build() -> ArrayMesh:
	var part := PartMesh.new()
	var columns := int((SOUTH_EAST.x - WEST) / CELL) + 1
	var rows := int((SOUTH_EAST.y - NORTH) / CELL) + 1
	for row in rows:
		for column in columns:
			var at := Vector2(WEST + column * CELL, NORTH + row * CELL)
			part.vertices.append(Vector3(at.x, height(at), at.y))
			var east := height(at + Vector2(1.0, 0)) - height(at - Vector2(1.0, 0))
			var south := height(at + Vector2(0, 1.0)) - height(at - Vector2(0, 1.0))
			part.normals.append(Vector3(-east, 2.0, -south).normalized())
			part.colors.append(Color.WHITE)
	for row in rows - 1:
		for column in columns - 1:
			var at := Vector2(WEST + (column + 0.5) * CELL, NORTH + (row + 0.5) * CELL)
			if not _is_open(at):
				continue
			var a := row * columns + column
			part.indices.append_array([a, a + 1, a + columns, a + 1, a + columns + 1, a + columns])
	return part.mesh()


static func _make_noise() -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = 0.02
	noise.fractal_octaves = 3
	return noise
