class_name CampSite
extends StaticBody3D
## What a camp looks like: stakes around tents, a fire, and the banner of whoever holds it.
## Once it is cleared the fire is out and the banner gone.

const HIDE := Color("8d6a55")
const WOOD := Color("6d5150")
const TIP := Color("cdb39a")
const BANNER := Vector2(1.5, 3.0)
const POLE := 5.4

var _title: String
var _definition: CampDefinition
var _emblem: Emblem.Id
var _fire := CampFire.new()
var _flag := Node3D.new()


## [param title] names it for [ReadyMade].
func _init(title: String, emblem: Emblem.Id, definition: CampDefinition) -> void:
	_title = title
	_emblem = emblem
	_definition = definition


func _ready() -> void:
	Stonework.fill(self, _title, Stonework.once(_raise), WorldMaterial.stone(0.12))
	add_child(_fire)
	_flag.position = _low(Vector2(0, -_definition.wide * 0.62)) + Vector3.UP * (POLE - 0.35)
	var banner := EmblemBanner.new(_emblem, BANNER, 0.08)
	banner.position.z = 0.12
	_flag.add_child(banner)
	add_child(_flag)


func show_cleared() -> void:
	_fire.put_out()
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_flag, "position:y", _flag.position.y - POLE, 1.4)
	tween.tween_callback(_flag.hide)
	tween.tween_callback(_flag.set_process_mode.bind(PROCESS_MODE_DISABLED))


## Built with the way in toward +Z.
func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = _title.hash()
	_stakes(m, chance)
	var side := _definition.wide * 0.6
	for tent: Vector3 in [Vector3(-side, -0.6, 62.0), Vector3(side, 0.8, -70.0)]:
		m.at(_low(Vector2(tent.x, tent.y)), tent.z, _tent.bind(m))
	m.at(_low(Vector2(0, -_definition.wide * 0.62)), 0.0, func() -> void:
		_log(m, Vector3(0, -0.4, 0), Vector3(0, POLE, 0), 0.11)
		_log(m, Vector3(-0.95, POLE - 0.3, 0.08), Vector3(0.95, POLE - 0.3, 0.08), 0.06)
		m.shape(PartMesh.new().cone(0.0, 0.12, 0.5, TIP, Vector3(0, POLE + 0.2, 0))))
	m.up_close(func() -> void:
		for stone in 9:
			var angle := TAU * stone / 9.0
			Boulder.raise(m, _low(Vector2.from_angle(angle) * 0.85) + Vector3.UP * 0.08, Vector3(0.36, 0.3, 0.32), stone, WorldMaterial.DEEP)
		for log in 4:
			var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * log / 4.0 + 0.4)
			_log(m, way * 0.6, way * -0.1 + Vector3.UP * 0.55, 0.07))


## Around the camp but for the way in, leaning outward.
func _stakes(m: Masonry, chance: RandomNumberGenerator) -> void:
	const COUNT := 26
	for index in COUNT:
		var angle := lerpf(PI * 0.68, PI * 2.32, float(index) / (COUNT - 1)) # +Z is a quarter turn
		if chance.randf() < 0.14:
			continue
		var out := Vector2.from_angle(angle + chance.randf_range(-0.04, 0.04))
		var foot := _low(out * _definition.wide)
		var tip := foot + Vector3(out.x, 0, out.y) * chance.randf_range(0.5, 0.95) + Vector3.UP * chance.randf_range(1.6, 2.4)
		var stake := PartMesh.new().sweep([foot + Vector3.DOWN * 0.3, foot.lerp(tip, 0.8), tip], [0.13, 0.11, 0.015], WOOD, Vector3(-out.y, 0, out.x), 1.0, 5)
		m.shape(stake)
		m.solid(stake)


## Hides over a ridge pole, open in front.
func _tent(m: Masonry) -> void:
	const HALF := 1.5
	const TALL := 2.3
	const LONG := 3.4
	var lean := rad_to_deg(atan2(HALF, TALL))
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(0.07, Vector2(HALF, TALL).length() + 0.25, LONG), HIDE.darkened(0.08 if side > 0.0 else 0.0), Vector3(side * HALF * 0.5, TALL * 0.5, 0), Vector3(0, 0, side * lean))
	_log(m, Vector3(0, TALL, LONG * 0.62), Vector3(0, TALL, -LONG * 0.62), 0.06)
	m.trim(Vector3(1.7, 1.5, 0.05), HIDE.darkened(0.3), Vector3(0, 0.75, -LONG * 0.44))


static func _log(m: Masonry, from: Vector3, to: Vector3, thick: float) -> void:
	var outward := Vector3.BACK if absf((to - from).normalized().z) < 0.7 else Vector3.RIGHT
	m.shape(PartMesh.new().sweep([from, to], [thick, thick * 0.85], WOOD, outward, 1.0, 5))


## A place in the camp, on the ground.
func _low(at: Vector2) -> Vector3:
	var seen := transform * Vector3(at.x, 0, at.y)
	return Vector3(at.x, CommonsRelief.height(Vector2(seen.x, seen.z)) - position.y, at.y)
