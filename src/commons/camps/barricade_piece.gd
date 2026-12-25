class_name BarricadePiece
extends StaticBody3D
## One pile of a barricade: solid until it breaks, then planks that fly apart and a low heap
## that stops nobody.

const WIDE := 4.3
const TOUGHNESS := 110.0
const TREMBLE := 0.18

var _title: String
var _kind: int
var _body := Breakable.new(Strikable.Stuff.WOOD, 1.9, TOUGHNESS)
var _heap := Node3D.new()
var _pile := StaticBody3D.new()
var _tremble: Tween


## [param kind] says what was piled up here.
func _init(title: String, kind: int) -> void:
	_title = title
	_kind = kind


func _ready() -> void:
	var wood := WorldMaterial.stone(0.12)
	collision_layer = 0
	Stonework.fill(_pile, _title, Stonework.once(_raise), wood)
	add_child(_pile)
	Stonework.show(_heap, _title + "_heap", Stonework.once(_scatter), wood)
	_heap.hide()
	add_child(_heap)
	_body.position.y = 0.9
	_body.struck.connect(func(_hit: HitDefinition) -> void: _shake())
	_body.broke.connect(_fall_apart)
	add_child(_body)


func is_standing() -> bool:
	return _body.available


func _shake() -> void:
	if _tremble:
		_tremble.kill()
	_pile.rotation.x = 0.05
	_tremble = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tremble.tween_property(_pile, "rotation:x", 0.0, TREMBLE * 2.0)


func _fall_apart() -> void:
	_pile.queue_free()
	_heap.show()
	add_child(FlyingPlanks.new(WorldMaterial.stone(0.12), WIDE))


## The front is +Z. Its top is level, for those who climb.
func _raise(m: Masonry) -> void:
	match _kind:
		0:
			_door(m, 0.7, 8.0)
			Timber.crate(m, Vector3(1.5, 1.7, 1.3), Vector3(-1.3, -0.1, 0), 5.0)
			Timber.crate(m, Vector3(1.6, 1.2, 1.3), Vector3(0.4, -0.1, -0.1), -6.0)
			Timber.crate(m, Vector3(1.2, 1.6, 1.2), Vector3(1.6, -0.1, 0), 9.0)
		1:
			Timber.crate(m, Vector3(1.9, 1.5, 1.3), Vector3(-1.1, -0.1, 0), -4.0)
			Timber.crate(m, Vector3(2.1, 1.1, 1.4), Vector3(1.0, -0.1, 0), 3.0)
			m.at(Vector3(0.9, 1.0, 0), 4.0, func() -> void:
				m.block(Vector3(2.0, 0.09, 0.9), Timber.PALE, Vector3(0, 0.62, 0))
				for leg: Vector2 in [Vector2(-0.9, 0.35), Vector2(0.9, 0.35), Vector2(-0.9, -0.35), Vector2(0.9, -0.35)]:
					m.trim(Vector3(0.09, 0.6, 0.09), Timber.WOOD, Vector3(leg.x, 0.3, leg.y)))
		2:
			_cart(m)
		3:
			Timber.crate(m, Vector3(1.7, 1.3, 1.3), Vector3(1.2, -0.1, -0.1), 6.0)
			m.block(Vector3(2.5, 1.35, 0.9), WorldMaterial.WORN, Vector3(-0.8, 0.55, -0.25))
			RoyalStone.throne_crest(m, Transform3D(Basis.from_euler(Vector3(-0.22, 0.08, 0.16)), Vector3(-0.8, 0.05, 0.62)))
		4:
			_door(m, -0.8, -7.0)
			Timber.crate(m, Vector3(1.4, 1.2, 1.3), Vector3(-1.4, -0.1, 0), 7.0)
			Timber.crate(m, Vector3(1.5, 1.7, 1.2), Vector3(0.1, -0.1, 0), -3.0)
			Timber.crate(m, Vector3(1.4, 1.3, 1.3), Vector3(1.5, -0.1, 0.1), 4.0)
	_pikes(m)


## A cart on its side, with its wheels to the front, and what it carried behind it.
func _cart(m: Masonry) -> void:
	m.block(Vector3(3.7, 1.8, 0.2), Timber.PALE, Vector3(0, 0.8, 0.4))
	for plank in 5:
		m.trim(Vector3(3.8, 0.05, 0.06), Timber.WOOD, Vector3(0, 0.05 + plank * 0.38, 0.52))
	Timber.crate(m, Vector3(1.8, 1.6, 1.3), Vector3(-0.9, -0.1, -0.25), 0.0)
	Timber.crate(m, Vector3(1.85, 1.8, 1.3), Vector3(0.9, -0.1, -0.2), 0.0)
	for side: float in [-1.0, 1.0]:
		Timber.wheel(m, 0.72, Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(side * 1.1, 0.95, 0.78)))


## Somebody's front door, leaning on the pile.
func _door(m: Masonry, across: float, lean: float) -> void:
	m.within(Transform3D(Basis.from_euler(Vector3(-0.24, 0.05, deg_to_rad(lean))), Vector3(across, 0.75, 0.82)), func() -> void:
		m.trim(Vector3(1.1, 1.9, 0.1), Color("8c4a45"), Vector3.ZERO)
		for bar: float in [-0.55, 0.55]:
			m.trim(Vector3(0.95, 0.14, 0.05), Timber.WOOD, Vector3(0, bar, 0.06))
		m.shape(PartMesh.new().ball(0.07, RoyalStone.GOLD, Vector3(0.4, 0, 0.1))))


## Sharpened sticks between it all, pointing at whoever comes.
func _pikes(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 40 + _kind
	for index in 5:
		var foot := Vector3(-1.9 + index * 0.95 + chance.randf_range(-0.2, 0.2), chance.randf_range(-0.2, 0.3), 0.3)
		var tip := foot + Vector3(chance.randf_range(-0.5, 0.5), chance.randf_range(0.9, 1.4), chance.randf_range(1.1, 1.6))
		m.shape(PartMesh.new().sweep([foot, foot.lerp(tip, 0.8), tip], [0.08, 0.07, 0.01], Timber.WOOD, Vector3.RIGHT, 1.0, 5))


func _scatter(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 70 + _kind
	for index in 11:
		var at := Vector3(chance.randf_range(-1.9, 1.9), chance.randf_range(0.02, 0.16), chance.randf_range(-1.0, 1.0))
		var size := Vector3(chance.randf_range(0.7, 1.7), 0.07, chance.randf_range(0.14, 0.3))
		m.trim(size, Timber.PALE.lerp(Timber.WOOD, chance.randf()), at, Vector3(chance.randf_range(-9, 9), chance.randf() * 180.0, chance.randf_range(-8, 8)))
