class_name BreathLook
extends Node3D
## What streams out of a creature's mouth: a flat fan in the colour of its emblem, with a hotter one on it.
## Under it the ground is covered as far as the breath strikes, not further and not less.

## Seconds in which it reaches its full length, and in which it goes out.
const GROWING := 0.12
const DYING := 0.3
## Where it ends, in metres above the ground. It is flat: the owner did not want a cone.
const LANDING := 0.3
## The hotter fan on it: how wide it is and how far it reaches, compared to the whole, and how much higher it lies.
const CORE := 0.55
const CORE_REACH := 0.86
const CORE_LIFT := 0.06
## How wide it is at the mouth, as a share of its reach.
const OPENING := 0.06
const RAGGED := 0.08
## The part on the ground, in metres above it.
const LIFT := 0.09
const THIN := 0.8

var _onslaught: Onslaught
var _visual: ActorVisual
var _age := 0.0
var _left := 1.0
var _over := false
var _stream: Fumes
var _core: Fumes
var _ground: Fumes
var _parts: Array[Fumes] = []


func _init(onslaught: Onslaught) -> void:
	_onslaught = onslaught
	_visual = ActorVisual.of(onslaught.attacker.body)
	onslaught.ended.connect(func() -> void: _over = true)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var color := EmblemCatalog.color_of(onslaught.attacker.emblem)
	var arc := onslaught.definition.hit.arc
	_ground = Fumes.over_ground(arc, Color(color, THIN))
	_stream = Fumes.sheet(arc, OPENING, color, 0.0, RAGGED)
	_core = Fumes.sheet(arc * CORE, OPENING * CORE, color.lightened(0.3), 0.5)
	_parts = [_ground, _stream, _core]
	for part in _parts:
		add_child(part)


func _ready() -> void:
	_follow()


func _process(delta: float) -> void:
	_age += delta
	if _over:
		_left -= delta / DYING
		if _left <= 0.0:
			queue_free()
			return
	else:
		_follow()
	for part in _parts:
		part.show_moment(minf(_age / GROWING, 1.0), _left)


## It begins at the mouth, but its edge is that of what it strikes, which is measured from the attacker's middle.
func _follow() -> void:
	var forward := _onslaught.forward()
	var middle := _onslaught.attacker.position
	var reach := _onslaught.definition.hit.reach
	var from := _visual.mouth() if _visual else _onslaught.attacker.heart
	var end := middle + Vector3.UP * LANDING
	var higher := Vector3.UP * CORE_LIFT
	_stream.global_transform = Fumes.spanning(from, end, forward, reach)
	_core.global_transform = Fumes.spanning(from + higher, end + higher, forward, reach * CORE_REACH)
	_ground.global_transform = Transform3D(Basis.looking_at(forward).scaled(Vector3.ONE * reach), middle + Vector3.UP * LIFT)
