class_name PoolWater
extends MeshInstance3D
## The water of the Drinking Pool. Rings spread on it wherever somebody steps.

const SHADER: Shader = preload("res://assets/shaders/world/pool.gdshader")
const RIPPLES := 10
const LIFE := 2.2
const ROWS := 11
const COLUMNS := 44
## How far it reaches into the bank, which hides its edge.
const OVER := 1.4

var _ripples := PackedVector4Array()
var _next := 0
var _youngest := INF


func _ready() -> void:
	_ripples.resize(RIPPLES)
	mesh = ReadyMade.take("commons_pool", surface)
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	material_override = WorldMaterial.of(SHADER)
	global_position = PoolBed.middle()


func _process(delta: float) -> void:
	if _youngest > LIFE:
		return
	_youngest += delta
	for index in RIPPLES:
		_ripples[index].z += delta
	(material_override as ShaderMaterial).set_shader_parameter(&"ripples", _ripples)


func ripple(at: Vector3, strength: float) -> void:
	_ripples[_next] = Vector4(at.x, at.z, 0.0, strength)
	_next = (_next + 1) % RIPPLES
	_youngest = 0.0


## Seen from its middle. The red of a corner is how deep the water is there.
static func surface() -> Mesh:
	var part := PartMesh.new()
	var middle := Vector2(PoolBed.middle().x, PoolBed.middle().z)
	for row in ROWS + 1:
		for column in COLUMNS:
			var angle := TAU * column / COLUMNS
			var way := Vector2.from_angle(angle) * (PoolBed.shore(angle) + OVER) * sqrt(float(row) / ROWS)
			part.vertices.append(Vector3(way.x, 0, way.y))
			part.normals.append(Vector3.UP)
			part.colors.append(Color(maxf(PoolBed.LEVEL - HeightGrid.surface(middle + way), 0.0), 0, 0))
	for row in ROWS:
		for column in COLUMNS:
			var here := row * COLUMNS + column
			var beside := row * COLUMNS + (column + 1) % COLUMNS
			part.indices.append_array([here, here + COLUMNS, beside, beside, here + COLUMNS, beside + COLUMNS])
	return part.mesh()
