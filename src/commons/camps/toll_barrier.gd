class_name TollBarrier
extends StaticBody3D
## A striped bar across a gate. It turns up out of the way. Whoever jumps gets over it.

const HIGH := 1.0
const THICK := 0.13
const STRIPES := 7
const RAISED := deg_to_rad(82.0)
const SECONDS := 0.7
const DEEP := Color("5a4668")

var _title: String
var _long: float
var _arm := AnimatableBody3D.new()
var _swing: Tween


## It turns about its own place, and reaches [param long] metres toward +X.
func _init(title: String, long: float) -> void:
	_title = title
	_long = long


func _ready() -> void:
	collision_layer = 0
	_arm.position.y = HIGH
	Stonework.fill(_arm, _title, Stonework.once(_raise), WorldMaterial.stone(0.0))
	_arm.collision_layer = Ground.SOLID # nothing that the camera has to look past
	add_child(_arm)


func lift(up: bool) -> void:
	if _swing:
		_swing.kill()
	_swing = create_tween().set_trans(Tween.TRANS_BACK if up else Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_swing.tween_property(_arm, "rotation:z", RAISED if up else 0.0, SECONDS)


func _raise(m: Masonry) -> void:
	var stripe := _long / STRIPES
	for index in STRIPES:
		m.trim(Vector3(stripe, THICK * 2.0, THICK * 2.0), RoyalStone.GOLD if index % 2 == 0 else DEEP, Vector3((index + 0.5) * stripe, 0, 0))
	m.trim(Vector3(0.9, 0.5, 0.4), RoyalStone.ROBE, Vector3(-0.35, 0, 0))
	m.bar(Vector3(_long, 1.0, 0.3), Vector3(_long / 2.0, -0.35, 0))
