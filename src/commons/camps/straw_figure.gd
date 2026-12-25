class_name StrawFigure
extends StaticBody3D
## A figure of straw to practise on. It sways under a blow, and falls to pieces after a few.

const TOUGHNESS := 45.0
const STRAW := Color("d8b46a")
const DARK := Color("b0874c")
const RAG := Color("b8434a")

var _body := Breakable.new(Strikable.Stuff.WOOD, 0.6, TOUGHNESS)
var _doll := StaticBody3D.new()
var _sway: Tween


func _ready() -> void:
	collision_layer = 0
	Stonework.fill(_doll, "commons_straw_figure", Stonework.once(_raise), WorldMaterial.stone(0.0))
	_doll.collision_layer = Ground.SOLID
	add_child(_doll)
	_body.position.y = 1.1
	_body.struck.connect(func(_hit: HitDefinition) -> void: _shake())
	_body.broke.connect(_fall_apart)
	add_child(_body)


func _shake() -> void:
	if _sway:
		_sway.kill()
	_doll.rotation = Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	_sway = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_sway.tween_property(_doll, "rotation", Vector3.ZERO, 0.9)


func _fall_apart() -> void:
	_doll.queue_free()
	add_child(FlyingPlanks.new(WorldMaterial.stone(0.0), 0.9))


## It wears the emblem of those they expect.
static func _raise(m: Masonry) -> void:
	Timber.pole(m, Vector3(0, -0.4, 0), Vector3(0, 1.9, 0), 0.06)
	Timber.pole(m, Vector3(-0.72, 1.42, 0), Vector3(0.72, 1.42, 0), 0.05)
	m.shape(PartMesh.new().loft([[0.62, 0.05, 0.05], [0.6, 0.36, 0.3], [0.95, 0.24, 0.2], [1.35, 0.33, 0.25], [1.58, 0.12, 0.12]], STRAW, 8))
	m.shape(PartMesh.new().loft([[0.92, 0.27, 0.23], [1.0, 0.27, 0.23]], RAG, 8))
	m.shape(PartMesh.new().ball(0.21, STRAW, Vector3(0, 1.82, 0), Vector3(1, 1.15, 1)))
	m.shape(PartMesh.new().loft([[1.6, 0.17, 0.17], [1.67, 0.17, 0.17]], DARK, 8))
	for side: float in [-1.0, 1.0]:
		m.shape(PartMesh.new().sweep([Vector3(side * 0.28, 1.42, 0), Vector3(side * 0.6, 1.42, 0), Vector3(side * 0.88, 1.4, 0)], [0.13, 0.11, 0.17], STRAW, Vector3.UP, 1.0, 6))
	m.shape(RoyalStone.emblem(Emblem.Id.TORCH, RAG), Transform3D(Basis.from_scale(Vector3.ONE * 0.15), Vector3(0, 1.22, 0.285)))
	m.bar(Vector3(0.5, 1.9, 0.45), Vector3(0, 0.95, 0))
