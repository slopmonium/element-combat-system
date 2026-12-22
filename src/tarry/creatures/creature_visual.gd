class_name CreatureVisual
extends ActorVisual
## What the creatures of Tarry have in common: paint, the course of an action, and how they
## give way to a blow. Each kind builds its own body and moves it.
##
## In the light of this star nothing dies. Whoever is defeated gives up and goes.

const RECOVERY := 0.35
const TREMBLE := 0.12
## Beyond this they are not drawn.
const FAR := 70.0

var pace := 0.0
var helpless := false
## The named action going on, or empty.
var action := &""
## How far it has drawn back for the blow, how far the blow has come, and how far it has
## recovered. Each runs from 0 to 1, one after the other.
var windup := 0.0
var strike := 0.0
var recovery := 0.0
## How long ago it gave up, in seconds. Negative before that.
var gone := -1.0
var seconds := randf() * 10.0

var _material := FigureMaterial.new(FigureDefinition.new(), TarryPaint.WINDOW_LIGHT)
var _elapsed := 0.0
var _beat := 0.0
var _length := 1.0
var _speed := 1.0
var _push := Vector3.ZERO


func configure(_definition: ActorDefinition, _tint: Color) -> void:
	_build()


func play_action(animation: StringName, length: float, cues: PackedFloat32Array) -> void:
	action = animation
	_elapsed = 0.0
	_length = length
	_beat = cues[0] if not cues.is_empty() else length * 0.5


func stop_action() -> void:
	action = &""


func set_action_speed(speed: float) -> void:
	_speed = speed


func set_motion(share: float, _airborne: bool) -> void:
	pace = share


func set_helpless(value: bool) -> void:
	helpless = value


func play_defeat() -> void:
	action = &""
	gone = 0.0


func recoil(push: Vector3) -> void:
	_push = global_basis.orthonormalized().inverse() * push * TREMBLE


func flash(color: Color, length: float) -> void:
	_material.flash(color, length)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	seconds += delta
	if gone >= 0.0:
		gone += delta
	_material.advance(delta, false)
	_advance_action(delta * _speed)
	_push = _push.lerp(Vector3.ZERO, 1.0 - exp(-14.0 * delta))
	_move(delta)


## How far it is pushed aside right now.
func give() -> Vector3:
	return _push * (1.0 + 0.6 * sin(seconds * 90.0))


func _advance_action(delta: float) -> void:
	if action == &"":
		windup = move_toward(windup, 0.0, delta * 5.0)
		strike = move_toward(strike, 0.0, delta * 5.0)
		recovery = 0.0
		return
	const BLOW := 0.16
	_elapsed += delta
	windup = clampf(_elapsed / maxf(_beat - BLOW, 0.01), 0.0, 1.0)
	strike = clampf((_elapsed - _beat + BLOW) / BLOW, 0.0, 1.0)
	recovery = clampf((_elapsed - _beat - 0.12) / maxf(minf(RECOVERY, _length - _beat), 0.01), 0.0, 1.0)


## Adds a piece that is drawn with the creature's paint. [param title] names its shape.
func _piece(title: String, build: Callable, on: Node3D, at := Vector3.ZERO) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = ReadyMade.take("tarry_" + title, func() -> Mesh: return (build.call() as PartMesh).mesh())
	piece.material_override = _material
	piece.position = at
	piece.visibility_range_end = FAR
	on.add_child(piece)
	return piece


func _build() -> void:
	pass


## Called for every picture, once the numbers above are up to date.
func _move(_delta: float) -> void:
	pass
