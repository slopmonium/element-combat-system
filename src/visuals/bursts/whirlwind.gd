class_name Whirlwind
extends Node3D
## A column of turning air: a thin veil, streaks that wind up around it, and the petals it picks
## up. It grows from the ground, and can burst apart over it.

const AIR := preload("res://assets/shaders/effects/whirlwind.gdshader")
const PETALS := preload("res://assets/shaders/effects/swept_petals.gdshader")
const STREAKS := 34
const STREAK_STEPS := 22
const PETAL_COUNT := 260
## How far the petals are thrown when it bursts, against the air.
const PETALS_FLY := 0.26
const VEIL_AROUND := 32
const VEIL_UP := 12
## How far it can reach in any state, for whoever asks whether it is in view.
const BOUNDS := AABB(Vector3(-16, -1, -16), Vector3(32, 16, 32))

static var _streak_shape: ArrayMesh
static var _veil_shape: ArrayMesh
static var _petal_shape: ArrayMesh

var _veil: ShowPiece
var _streaks: ShowPiece
var _petals: ShowPiece


func _init(color: Color) -> void:
	_build_shapes()
	_veil = ShowPiece.new(_veil_shape, AIR).with(&"veil", true).with(&"color", color)
	_streaks = ShowPiece.new(_streak_shape, AIR).with(&"color", color)
	_petals = ShowPiece.new(_petal_shape, PETALS)
	_streaks.sorting_offset = 1.0
	for piece: ShowPiece in [_veil, _streaks, _petals]:
		add_child(piece)
	visible = false


## Builds the shapes too, so that they are there when the first one is needed.
static func materials() -> Array[Material]:
	_build_shapes()
	return EffectSamples.of_shaders([AIR, PETALS])


## [param flow] are the seconds it has turned. [param grown], [param burst] and [param strength] go from 0 to 1.
## So does [param petals], which says how much of them is left.
func show_moment(flow: float, grown: float, burst: float, strength: float, petals: float) -> void:
	visible = (strength > 0.0 or petals > 0.0) and grown > 0.0
	for piece: ShowPiece in [_veil, _streaks]:
		piece.with(&"flow", flow).with(&"grown", grown).with(&"burst", burst).with(&"strength", strength)
	_petals.with(&"flow", flow).with(&"grown", grown).with(&"burst", burst * PETALS_FLY).with(&"strength", petals)


## What passes in front of whoever is at [param place] turns thin.
func leave_visible(place: Vector3) -> void:
	for piece: ShowPiece in [_veil, _streaks]:
		piece.with(&"rider", place)


static func _build_shapes() -> void:
	if _streak_shape:
		return
	var chance := RandomNumberGenerator.new()
	chance.seed = 4
	_streak_shape = _strips(STREAKS, STREAK_STEPS, chance)
	_petal_shape = _strips(PETAL_COUNT, 1, chance)
	_veil_shape = _grid()


## Bands of quads. UV runs along and across each, and the colour is different for every one.
static func _strips(count: int, steps: int, chance: RandomNumberGenerator) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for strip in count:
		var first := strip * (steps + 1) * 2
		tool.set_color(Color((strip + chance.randf()) / count, chance.randf(), chance.randf(), chance.randf()))
		for step in steps + 1:
			for across in 2:
				tool.set_uv(Vector2(float(step) / steps, across))
				tool.add_vertex(Vector3.ZERO)
		for step in steps:
			var corner := first + step * 2
			for index: int in [corner, corner + 1, corner + 3, corner, corner + 3, corner + 2]:
				tool.add_index(index)
	return _finished(tool)


## All around and up, with its first column repeated at the end.
static func _grid() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_color(Color.WHITE)
	for around in VEIL_AROUND + 1:
		for up in VEIL_UP + 1:
			tool.set_normal(Vector3.UP)
			tool.set_uv(Vector2(float(around) / VEIL_AROUND, float(up) / VEIL_UP))
			tool.add_vertex(Vector3.ZERO)
	for around in VEIL_AROUND:
		for up in VEIL_UP:
			var corner := around * (VEIL_UP + 1) + up
			for index: int in [corner, corner + 1, corner + VEIL_UP + 2, corner, corner + VEIL_UP + 2, corner + VEIL_UP + 1]:
				tool.add_index(index)
	return _finished(tool)


static func _finished(tool: SurfaceTool) -> ArrayMesh:
	var mesh := tool.commit()
	mesh.custom_aabb = BOUNDS
	return mesh
