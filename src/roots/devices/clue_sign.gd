class_name ClueSign
extends Node3D
## What a clue shows: the emblem of a stone, and below it as many claw marks as the stone has its place
## in the order. One that has none is struck out. It stands upright around 0 and looks toward +Z.

const SIZE := 0.52
const MARKS_APART := 0.23
const MARK := Vector2(0.075, 0.42)
const CLAW := Color("7dffb0")
const STRUCK := Color("ff5a7a")

static var _marks: Dictionary[int, ArrayMesh] = {}


## [param painted] hands out what a colour is painted with.
func _init(emblem: Emblem.Id, marks: int, painted: Callable) -> void:
	var glyph := _add(EmblemGlyph.mesh(emblem), painted.call(EmblemCatalog.color_of(emblem)))
	glyph.scale = Vector3.ONE * SIZE
	glyph.position.y = 0.45
	if marks not in _marks:
		_marks[marks] = _clawed(marks) if marks > 0 else _struck_out()
	_add(_marks[marks], painted.call(CLAW if marks > 0 else STRUCK)).position.z = 0.02


func _add(mesh: Mesh, material: Material) -> MeshInstance3D:
	var result := RoomDevice.seen(mesh, material)
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(result)
	return result


static func _clawed(count: int) -> ArrayMesh:
	var part := PartMesh.new()
	for index in count:
		var middle := Vector2((index - (count - 1) / 2.0) * MARKS_APART, -0.62 + 0.04 * (index % 2))
		var lean := Vector2(0.1, MARK.y)
		ScriptWork.face(part, [middle + lean, middle + Vector2(MARK.x, 0.05), middle - lean, middle - Vector2(MARK.x, 0.0)])
	return part.mesh()


## A heavy stroke through the emblem, as over a word that nobody is meant to read.
static func _struck_out() -> ArrayMesh:
	var part := PartMesh.new()
	ScriptWork.stroke(part, Vector2(-0.72, 0.3), Vector2(0.72, 0.58), 0.1)
	ScriptWork.stroke(part, Vector2(-0.6, -0.62), Vector2(0.6, -0.62), 0.05)
	return part.mesh()
