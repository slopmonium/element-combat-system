class_name DiveLook
extends Node3D
## The air that tears off the wings and the tail of whoever dives through the world.

const TRAILS: Dictionary[StringName, float] = {&"fingers_l": 0.34, &"fingers_r": 0.34, &"tail_tip": 0.5}
const LENGTH := 4.2 ## metres
const GROWING := 0.22 ## seconds
const DYING := 0.35

var _onslaught: Onslaught
var _visual: ActorVisual
var _trails: Dictionary[StringName, AirTrail] = {}
var _age := 0.0
var _left := 1.0
var _over := false


func _init(onslaught: Onslaught) -> void:
	_onslaught = onslaught
	_visual = ActorVisual.of(onslaught.attacker.body)
	onslaught.ended.connect(func() -> void: _over = true)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	var color := EmblemCatalog.color_of(_onslaught.attacker.emblem)
	for title in TRAILS:
		var trail := AirTrail.new(color, TRAILS[title])
		_trails[title] = trail
		add_child(trail)
		trail.global_position = _visual.joint(title).origin
		trail.clear()


func _process(delta: float) -> void:
	_age += delta
	if _over:
		_left -= delta / DYING
	if _left <= 0.0 or not is_instance_valid(_visual):
		queue_free()
		return
	for title in _trails:
		_trails[title].reach(_visual.joint(title).origin, LENGTH * minf(_age / GROWING, 1.0) * _left)
