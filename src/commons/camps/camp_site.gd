class_name CampSite
extends StaticBody3D
## What every camp has: a fire in its middle, and the banner of whoever holds it. Once it is
## cleared the fire is out and the banner gone. The rest is up to its kind.

const TIP := Color("cdb39a")
const BANNER := Vector2(1.5, 3.0)
const POLE := 5.4

var _title: String
var _definition: CampDefinition
var _fire := CampFire.new()
var _flag := Node3D.new()
var _emblem: Emblem.Id


## [param title] names it for [ReadyMade].
func _init(title: String, emblem: Emblem.Id, definition: CampDefinition) -> void:
	_title = title
	_emblem = emblem
	_definition = definition


func _ready() -> void:
	Stonework.fill(self, _title, Stonework.once(_raise), WorldMaterial.stone(0.12))
	_fire.scale = Vector3.ONE * _fire_size()
	_fire.position = low(_fire_place())
	add_child(_fire)
	_flag.position = low(_flag_place()) + Vector3.UP * (POLE - 0.35)
	var banner := EmblemBanner.new(_emblem, BANNER, 0.08)
	banner.position.z = 0.12
	_flag.add_child(banner)
	add_child(_flag)


## Whether those who live here have somebody against them.
func show_alarmed(_alarmed: bool) -> void:
	pass


func show_cleared() -> void:
	_fire.put_out()
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_flag, "position:y", _flag.position.y - POLE, 1.4)
	tween.tween_callback(_flag.hide)
	tween.tween_callback(_flag.set_process_mode.bind(PROCESS_MODE_DISABLED))


## Builds it with the way in toward +Z.
func _raise(m: Masonry) -> void:
	_flagpole(m)
	_fireplace(m)


func _fire_size() -> float:
	return 1.0


func _fire_place() -> Vector2:
	return Vector2.ZERO


func _flag_place() -> Vector2:
	return Vector2(0, -_definition.wide * 0.62)


func _flagpole(m: Masonry) -> void:
	m.at(low(_flag_place()), 0.0, func() -> void:
		Timber.pole(m, Vector3(0, -0.4, 0), Vector3(0, POLE, 0), 0.11)
		Timber.pole(m, Vector3(-0.95, POLE - 0.3, 0.08), Vector3(0.95, POLE - 0.3, 0.08), 0.06)
		m.shape(PartMesh.new().cone(0.0, 0.12, 0.5, TIP, Vector3(0, POLE + 0.2, 0))))


func _fireplace(m: Masonry) -> void:
	var size := _fire_size()
	var middle := low(_fire_place())
	m.up_close(func() -> void:
		for stone in 9:
			var angle := TAU * stone / 9.0
			Boulder.raise(m, low(_fire_place() + Vector2.from_angle(angle) * 0.85 * size) + Vector3.UP * 0.08, Vector3(0.36, 0.3, 0.32) * size, stone, WorldMaterial.DEEP)
		for log in 4:
			var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * log / 4.0 + 0.4) * size
			Timber.pole(m, middle + way * 0.6, middle + way * -0.1 + Vector3.UP * 0.55 * size, 0.07 * size))


## A place in the camp, on the ground.
func low(at: Vector2) -> Vector3:
	var seen := transform * Vector3(at.x, 0, at.y)
	return Vector3(at.x, CommonsRelief.height(Vector2(seen.x, seen.z)) - position.y, at.y)
