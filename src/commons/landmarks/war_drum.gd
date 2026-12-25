class_name WarDrum
extends StaticBody3D
## A drum as tall as a person, in a frame that tilts its skin toward whoever strikes it.

signal beaten

const RADIUS := 0.95
const HIDE := Color("dcc3a0")
const SHELL := Color("8c4a45")
const TILT := -62.0

var _skin := Node3D.new()
var _shiver: Tween


func _ready() -> void:
	var material := WorldMaterial.stone(0.05)
	Stonework.fill(self, "commons_war_drum", Stonework.once(_raise), material)
	Stonework.show(_skin, "commons_war_drum_skin", Stonework.once(_stretch), material)
	_skin.transform = _tilted()
	add_child(_skin)
	var strikable := Strikable.new(Strikable.Stuff.DRUM, 1.0)
	strikable.position.y = 1.0
	strikable.struck.connect(func(_hit: HitDefinition) -> void:
		_shake()
		beaten.emit())
	add_child(strikable)


func _shake() -> void:
	if _shiver:
		_shiver.kill()
	_skin.scale = Vector3(1.0, 0.2, 1.0)
	_shiver = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_shiver.tween_property(_skin, "scale", Vector3.ONE, 0.8)


## +Y leads out through the skin, which faces +Z and up.
static func _tilted() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0 + TILT + 20.0)), Vector3(0, 1.15, 0))


func _raise(m: Masonry) -> void:
	m.within(_tilted(), func() -> void:
		var shell := PartMesh.new().loft([[-0.75, RADIUS * 0.7, RADIUS * 0.7], [-0.2, RADIUS * 0.98, RADIUS * 0.98], [0.55, RADIUS, RADIUS]], SHELL, 16)
		m.shape(shell)
		m.solid(shell)
		for peg in 12:
			var way := Vector3(sin(TAU * peg / 12.0), 0, cos(TAU * peg / 12.0))
			Timber.pole(m, way * RADIUS * 1.04 + Vector3.UP * 0.5, way * RADIUS * 0.8 + Vector3.DOWN * 0.7, 0.025, HIDE))
	for side: float in [-1.0, 1.0]:
		for lean: float in [-0.7, 0.7]:
			Timber.pole(m, Vector3(side * 1.12, -0.3, lean), Vector3(side * 1.12, 1.5, -lean * 0.25), 0.08)
		Timber.pole(m, Vector3(side * 1.12, 1.15, 0), Vector3(side * 0.8, 1.15, 0), 0.07)
	m.bar(Vector3(2.0, 1.9, 1.4), Vector3(0, 0.95, 0))


func _stretch(m: Masonry) -> void:
	m.shape(PartMesh.new().loft([[0.5, RADIUS * 1.05, RADIUS * 1.05], [0.62, RADIUS * 1.04, RADIUS * 1.04], [0.68, RADIUS * 0.6, RADIUS * 0.6], [0.7, 0.02, 0.02]], HIDE, 16))
