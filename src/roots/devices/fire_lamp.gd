class_name FireLamp
extends RoomDevice
## A cold lamp. A flame that somebody carries past it lights it for good.

signal lit

const NEAR := 2.0

var is_lit := false

var _color: Color


func _init(color: Color) -> void:
	_color = color
	add_child(seen(Hearth.bowl().mesh(), WorldMaterial.stone(0.0)))


func is_beside(at: Vector3) -> bool:
	return not is_lit and Vector2(at.x, at.z).length() < NEAR and absf(at.y) < 2.5


func light() -> void:
	is_lit = true
	var flame := FlameLook.new(_color)
	flame.position.y = 0.95
	add_child(flame)
	tell(Deed.KINDLE)
	lit.emit()
