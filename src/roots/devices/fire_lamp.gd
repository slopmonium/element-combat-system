class_name FireLamp
extends RoomDevice
## A cold lamp in a cup of roots. A flame that somebody carries past it lights it for good.

signal lit

const NEAR := 2.0
const CUP := 1.35
const REACH := 16.0
const STRENGTH := 15.0

var is_lit := false

var _color: Color

static var _shape: ArrayMesh


func _init(color: Color) -> void:
	_color = color
	if _shape == null:
		_shape = _cup()
	add_child(seen(_shape, WorldMaterial.living_wood()))


func is_beside(at: Vector3) -> bool:
	return not is_lit and Vector2(at.x, at.z).length() < NEAR and absf(at.y) < 2.5


func light() -> void:
	is_lit = true
	var flame := FlameLook.new(_color, REACH, LampStrength.of(STRENGTH))
	flame.position.y = CUP - 0.1
	flame.size = 1.3
	add_child(flame)
	tell(Deed.KINDLE)
	lit.emit()


## Five roots that grew around each other and hold a bowl.
static func _cup() -> ArrayMesh:
	var m := Masonry.new()
	var chance := RandomNumberGenerator.new()
	chance.seed = 4
	for index in 5:
		var path: Array[Vector3] = []
		for step: Array in [[0.0, 0.62, 0.0], [0.3, 0.24, 0.5], [0.8, 0.17, 1.1], [1.15, 0.42, 1.5], [CUP + 0.2, 0.5, 1.7]]:
			var turn: float = TAU * index / 5.0 + step[2]
			path.append(Vector3(cos(turn) * step[1], step[0], sin(turn) * step[1]))
		RootWork.root(m, path, 0.13, 0.05, chance)
	m.shape(PartMesh.new().loft([[0.95, 0.12, 0.12], [1.12, 0.38, 0.38], [CUP, 0.46, 0.46], [CUP - 0.06, 0.36, 0.36], [CUP - 0.14, 0.02, 0.02]], RootWork.DARK, 10))
	return m.part.mesh()
