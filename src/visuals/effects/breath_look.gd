class_name BreathLook
extends Node3D
## What streams out of a creature's mouth: a cone in the colour of its emblem, with a hotter one inside.

const MOUTH := &"jaw"
## Seconds in which it reaches its full length, and in which it goes out.
const GROWING := 0.22
const DYING := 0.3
## How high it is at its far end, against how wide it is there.
const FLATNESS := 0.42
## Where its middle ends, in metres above the ground.
const LANDING := 0.7
## The inner cone, compared to the outer.
const CORE := 0.5
const OPENING := Vector2(0.09, 1.0)
## Where the mouth is from the joint of the jaw, ahead and up, as shares of the attacker's height.
const LIPS := Vector2(0.18, -0.09)

var _onslaught: Onslaught
var _visual: ActorVisual
var _wide: float
var _age := 0.0
var _left := 1.0
var _over := false
var _cones: Array[Fumes] = []


func _init(onslaught: Onslaught) -> void:
	_onslaught = onslaught
	_visual = ActorVisual.of(onslaught.attacker.body)
	_wide = tan(deg_to_rad(onslaught.definition.hit.arc / 2.0))
	onslaught.ended.connect(func() -> void: _over = true)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var color := EmblemCatalog.color_of(onslaught.attacker.emblem)
	_cones = [Fumes.new(OPENING, color), Fumes.new(OPENING, color.lightened(0.3), 0.5)]
	_cones[1].scale = Vector3(CORE, CORE, 0.8)
	for cone in _cones:
		add_child(cone)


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
	for cone in _cones:
		cone.show_moment(minf(_age / GROWING, 1.0), _left)


func _follow() -> void:
	var forward := _onslaught.forward()
	var attacker := _onslaught.attacker
	var from := (_visual.joint(MOUTH).origin if _visual else attacker.heart) + (forward * LIPS.x + Vector3.UP * LIPS.y) * attacker.height
	var way := attacker.position + forward * _onslaught.definition.hit.reach + Vector3.UP * LANDING - from
	var width := way.length() * _wide
	global_transform = Transform3D(Basis.looking_at(way).scaled_local(Vector3(width, width * FLATNESS, way.length())), from)
