class_name BreathLook
extends Node3D
## What streams out of a creature's mouth: a cone in the colour of its emblem, with a hotter one inside.
## Under it the ground is covered as far as the breath strikes, not further and not less.

## Seconds in which it reaches its full length, and in which it goes out.
const GROWING := 0.12
const DYING := 0.3
## How high it is at its far end, against how wide it is there.
const FLATNESS := 0.42
## Where its middle ends, in metres above the ground.
const LANDING := 0.7
## The inner cone, compared to the outer.
const CORE := 0.5
const OPENING := Vector2(0.09, 1.0)
const RAGGED := 0.14
## The part on the ground, in metres above it.
const LIFT := 0.09
const THIN := 0.8

var _onslaught: Onslaught
var _visual: ActorVisual
var _wide: float
var _age := 0.0
var _left := 1.0
var _over := false
var _stream := Node3D.new()
var _ground: Fumes
var _parts: Array[Fumes] = []


func _init(onslaught: Onslaught) -> void:
	_onslaught = onslaught
	_visual = ActorVisual.of(onslaught.attacker.body)
	_wide = tan(deg_to_rad(onslaught.definition.hit.arc / 2.0))
	onslaught.ended.connect(func() -> void: _over = true)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var color := EmblemCatalog.color_of(onslaught.attacker.emblem)
	var core := Fumes.new(OPENING, color.lightened(0.3), 0.5)
	core.scale = Vector3(CORE, CORE, 0.8)
	_ground = Fumes.over_ground(onslaught.definition.hit.arc, Color(color, THIN))
	_parts = [Fumes.new(OPENING, color, 0.0, RAGGED), core, _ground]
	_stream.add_child(_parts[0])
	_stream.add_child(core)
	add_child(_stream)
	add_child(_ground)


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


## From the mouth it widens until it is as wide as what it strikes, which is measured from the
## attacker's middle.
func _follow() -> void:
	var forward := _onslaught.forward()
	var middle := _onslaught.attacker.position
	var reach := _onslaught.definition.hit.reach
	var from := _visual.mouth() if _visual else _onslaught.attacker.heart
	var way := middle + forward * reach + Vector3.UP * LANDING - from
	var width := reach * _wide
	_stream.global_transform = Transform3D(Basis.looking_at(way).scaled_local(Vector3(width, width * FLATNESS, way.length())), from)
	_ground.global_transform = Transform3D(Basis.looking_at(forward).scaled(Vector3.ONE * reach), middle + Vector3.UP * LIFT)
