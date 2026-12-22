class_name BasketLift
extends Node3D
## A basket on a rope, from the star's perch down to the square. Somebody has to let it down
## from the top before it can be used. It does not carry the lamp.

signal set_off(at: Vector3)

const DROP := TownPlan.PERCH_HEIGHT + Hollow.DEPTH - 0.32
const SPEED := 7.5
const SECONDS := DROP / SPEED
const SIZE := 1.7

@export var circle: LampCircle

var _is_down := false
var _is_let_down := false
var _is_moving := false

var _basket := AnimatableBody3D.new()
var _inside := Usable.new()
var _above := Usable.new()
var _below := Usable.new()
var _note := Inscription.new("The rope goes slack.", 0.0)


## Stands at the edge of the perch.
func _ready() -> void:
	add_child(Structure.fixed("tarry_lift", _crane, TarryMaterial.built()))
	_basket.sync_to_physics = false
	Structure.fill(_basket, "tarry_basket", _weave, TarryMaterial.built())
	add_child(_basket)
	_add_handle(_basket, _inside, Vector3(0, 1.0, 0), 1.5)
	_add_handle(self, _above, Vector3(-1.9, 1.0, -1.3), 2.0)
	_add_handle(self, _below, Vector3(-1.6, 1.0 - DROP, 0.6), 2.6)
	_note.position = Vector3(0, 1.0, 0)
	_basket.add_child(_note)


func _process(_delta: float) -> void:
	var slack := is_slack()
	_inside.prompt = "Go up" if _is_down else "Go down"
	_inside.available = _is_let_down and not _is_moving and not slack
	_above.prompt = "Pull up the basket" if _is_let_down else "Let down the basket"
	_above.available = not _is_moving and not slack and (_is_down or not _is_let_down)
	_below.prompt = "Call the basket"
	_below.available = _is_let_down and not _is_moving and not _is_down
	_note.reach = 2.4 if slack and _is_let_down else 0.0


func _add_handle(where: Node3D, handle: Usable, at: Vector3, from: float) -> void:
	handle.position = at
	handle.reach = from
	handle.used.connect(let_down)
	where.add_child(handle)


## The lamp is too near for it to hold anyone.
func is_slack() -> bool:
	return circle.touches(_basket.global_position + Vector3.UP, 0.5)


## To the other end: down, or up again.
func let_down() -> void:
	_is_let_down = true
	_is_moving = true
	set_off.emit(_basket.global_position + Vector3.UP * 2.0)
	var to := 0.0 if _is_down else -DROP
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_basket, ^"position:y", to, SECONDS)
	await tween.finished
	_is_down = not _is_down
	_is_moving = false


func _crane(m: Masonry) -> void:
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(0.18, 3.4, 0.18), TarryPaint.TIMBER, Vector3(-1.2, 1.6, side * 1.1))
		m.trim(Vector3(1.7, 0.16, 0.16), TarryPaint.TIMBER, Vector3(-0.5, 3.2, side * 1.1))
	m.block(Vector3(0.2, 0.2, 2.6), TarryPaint.TIMBER, Vector3(0, 3.35, 0))
	Household.rope(m, Vector3(0, 3.3, 0), Vector3(0, 0.4 - DROP, 0), 0.06)
	m.block(Vector3(SIZE + 0.9, 0.5, SIZE + 0.9), TarryPaint.STONE, Vector3(0, -DROP - 0.39, 0))


func _weave(m: Masonry) -> void:
	m.block(Vector3(SIZE, 0.14, SIZE), TarryPaint.BOARD, Vector3(0, -0.07, 0))
	for side in 4:
		m.at(Vector3.ZERO, side * 90.0, func() -> void:
			for bar in 6:
				m.trim(Vector3(0.09, 0.8, 0.06), TarryPaint.WOOD, Vector3((bar - 2.5) * SIZE / 6.0, 0.4, SIZE / 2.0))
			for level: float in [0.3, 0.8]:
				m.trim(Vector3(SIZE + 0.06, 0.09, 0.09), TarryPaint.ROPE, Vector3(0, level, SIZE / 2.0))
			if side != 3:
				m.bar(Vector3(SIZE, 0.45, 0.08), Vector3(0, 0.22, SIZE / 2.0)))
