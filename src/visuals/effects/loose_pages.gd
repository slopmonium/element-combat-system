class_name LoosePages
extends MeshInstance3D
## Sheets of paper that fly up, tumble down and are gone. All of them are one mesh, drawn anew in
## each picture.

const PAPER := Color("efe6d2")
const INK := Color("8d7f92")
const SIZE := Vector2(0.21, 0.29)
const LIFE := Vector2(1.3, 2.3)
const DRAG := 2.6
## How fast a sheet sinks once the air holds it, and how far it swings to the sides.
const SINKING := 0.9
const SWING := 0.7


class Sheet:
	var at: Vector3
	var speed: Vector3
	var turn: Vector3
	var spin: Vector3
	var life: float
	var age := 0.0


var _sheets: Array[Sheet] = []
var _drawing := ImmediateMesh.new()


## [param count] sheets out of a body this [param high], thrown apart with [param force].
func _init(count: int, high: float, force: float) -> void:
	for index in count:
		var sheet := Sheet.new()
		var way := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
		sheet.at = way * randf_range(0.05, 0.3) + Vector3.UP * randf_range(0.25, 1.0) * high
		sheet.speed = way * randf_range(0.4, 1.0) * force + Vector3.UP * randf_range(0.2, 0.9) * force
		sheet.turn = Vector3(randf(), randf(), randf()) * TAU
		sheet.spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 6.0
		sheet.life = randf_range(LIFE.x, LIFE.y)
		_sheets.append(sheet)
	mesh = _drawing
	material_override = Stonework.shine()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 7, 8))


func _process(delta: float) -> void:
	_drawing.clear_surfaces()
	_sheets = _sheets.filter(func(sheet: Sheet) -> bool: return sheet.age < sheet.life)
	if _sheets.is_empty():
		queue_free()
		return
	_drawing.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for sheet in _sheets:
		_fly(sheet, delta)
		_draw_sheet(sheet)
	_drawing.surface_end()


func _fly(sheet: Sheet, delta: float) -> void:
	sheet.age += delta
	sheet.speed = sheet.speed.lerp(Vector3.DOWN * SINKING, 1.0 - exp(-DRAG * delta))
	var swing := Vector3.RIGHT.rotated(Vector3.UP, sheet.turn.y) * cos(sheet.age * 5.0 + sheet.turn.x) * SWING
	sheet.at += (sheet.speed + swing) * delta
	sheet.turn += sheet.spin * delta


## Seen from both sides, and darker when it stands upright.
func _draw_sheet(sheet: Sheet) -> void:
	var size := SIZE * smoothstep(0.0, 0.35, sheet.life - sheet.age) / 2.0
	var turned := Basis.from_euler(sheet.turn)
	var tone := PAPER.lerp(INK, 0.45 * (1.0 - absf(turned.z.y)))
	var corners: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		corners.append(sheet.at + turned * Vector3(corner.x * size.x, corner.y * size.y, 0))
	for index: int in [0, 1, 2, 0, 2, 3, 2, 1, 0, 3, 2, 0]:
		_drawing.surface_set_color(tone)
		_drawing.surface_add_vertex(corners[index])
