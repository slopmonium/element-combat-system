class_name WagonWheel
extends Node3D
## A wheel of a wagon. It turns as far as the wagon rolls, and breaks under enough blows.

const RADIUS := 0.62
const TOUGHNESS := 80.0
const TREMBLE := 0.2
## Nobody can tell from further away whether it has wheels.
const FAR := 130.0

var body := Breakable.new(Strikable.Stuff.WOOD, 0.8, TOUGHNESS)

var _rim := Node3D.new()
var _tremble: Tween


func _ready() -> void:
	Stonework.show(_rim, "commons_wagon_wheel", Stonework.once(func(m: Masonry) -> void:
		Timber.wheel(m, RADIUS, Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3.ZERO))
		m.within(Transform3D(Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.BACK, PI / 6.0), Vector3.ZERO), func() -> void:
			for spoke in 3:
				var way := Vector3.RIGHT.rotated(Vector3.BACK, PI * spoke / 3.0) * RADIUS
				Timber.pole(m, -way, way, 0.045, Timber.PALE))), WorldMaterial.stone(0.0))
	for part: MeshInstance3D in _rim.get_children():
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # a dozen of them is too many
		part.visibility_range_end = FAR
	add_child(_rim)
	add_child(body)
	body.struck.connect(func(_hit: HitDefinition) -> void: _shake())
	body.broke.connect(_fall_apart)


func is_whole() -> bool:
	return body.available


func roll(metres: float) -> void:
	_rim.rotation.x = fposmod(_rim.rotation.x - metres / RADIUS, TAU)


func mend() -> void:
	body.restore()
	_rim.show()


func _shake() -> void:
	if _tremble:
		_tremble.kill()
	_rim.rotation.z = 0.16
	_tremble = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tremble.tween_property(_rim, "rotation:z", 0.0, TREMBLE * 2.0)


func _fall_apart() -> void:
	_rim.hide()
	add_child(FlyingPlanks.new(WorldMaterial.stone(0.12), 1.4))
