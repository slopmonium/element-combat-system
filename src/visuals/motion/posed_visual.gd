class_name PosedVisual
extends ActorVisual
## Shows a body one pose at a time: what it does when idle, its actions, the change from one
## to the other, and how it gives way to blows. Extend this for each kind of body.

const INTO_ACTION := 0.06
const OUT_OF_ACTION := 0.20
const DEFEAT_SECONDS := 1.0

var _carriage := Carriage.new()
var _inertia := Inertia.new()
var _tremble := Tremble.new()
var _sun := SunProbe.new()
var _material: FigureMaterial
var _defeated := false

var _clip: Clip
var _elapsed := 0.0
var _cues: PackedFloat32Array = []
var _length := 1.0
var _action_speed := 1.0

var _shown: Pose
var _before: Pose
var _change_left := 0.0
var _change_length := 1.0


func play_action(animation: StringName, seconds: float, cues: PackedFloat32Array) -> void:
	_begin_change(minf(INTO_ACTION, cues[0] * 0.4 if not cues.is_empty() else INTO_ACTION))
	_clip = _find(animation)
	_elapsed = 0.0
	_length = seconds
	_cues = cues


func stop_action() -> void:
	if _clip == null or _defeated:
		return
	_begin_change(OUT_OF_ACTION)
	_clip = null


func set_action_speed(speed: float) -> void:
	_action_speed = speed


func set_motion(pace: float, airborne: bool) -> void:
	_carriage.is_walking = pace > 0.06
	_carriage.airborne = airborne


func set_course(course: float) -> void:
	_carriage.course = course


func set_panicking(panicking: bool) -> void:
	_carriage.panicking = panicking


func set_helpless(helpless: bool) -> void:
	_carriage.reeling = helpless


func set_asleep(asleep: bool) -> void:
	if asleep != _carriage.asleep:
		_carriage.asleep = asleep
		_material.dim(asleep)


func play_defeat() -> void:
	play_action(&"defeat", DEFEAT_SECONDS, [])
	_action_speed = 1.0
	_defeated = true


func flash(color: Color, seconds: float) -> void:
	_material.flash(color, seconds)


func burn(heat: float) -> void:
	_material.burn(heat)


func shine(strength: float) -> void:
	_material.shine(strength)


func sweeps() -> Array[Sweep]:
	if _clip == null or _clip.beats.is_empty():
		return []
	return _sweeps_at(_clip, _clip.beat_near(_clip.progress(_elapsed, _cues, _length)))


func recoil(push: Vector3) -> void:
	var local := global_basis.orthonormalized().inverse() * push
	_inertia.take_blow(local)
	_tremble.start(local)


func _ready() -> void:
	add_child(_sun)


func _process(delta: float) -> void:
	if _shown == null or not is_visible_in_tree():
		return
	_material.advance(delta, _defeated or _carriage.asleep)
	_sun.advance(global_position, delta)
	_material.light_up(_sun.sunlit)
	_inertia.observe(global_transform, delta)
	_shown = _changing(_wanted(delta), delta)
	_show(_shown, _tremble.offset(), delta)


## The clip of an action.
func _find(_animation: StringName) -> Clip:
	return null


## What the body does when it is not acting. Called every picture.
func _idle(_delta: float) -> Pose:
	return null


## Puts the body into a pose, shaken by [param offset].
func _show(_pose: Pose, _offset: Vector3, _delta: float) -> void:
	pass


## How the weapons travel through one of a clip's beats.
func _sweeps_at(_from: Clip, _beat: float) -> Array[Sweep]:
	return []


func _wanted(delta: float) -> Pose:
	_carriage.advance(delta)
	var idle := _idle(delta)
	if _clip == null or (_carriage.reeling and not _defeated):
		return idle
	_elapsed += delta * _action_speed
	return _clip.sample(_clip.progress(_elapsed, _cues, _length))


func _begin_change(seconds: float) -> void:
	_before = _shown.unwound()
	_change_length = maxf(seconds, 0.01)
	_change_left = _change_length


## Carries over from what was shown before.
func _changing(wanted: Pose, delta: float) -> Pose:
	if _change_left <= 0.0:
		return wanted
	_change_left -= delta
	return _before.blended(wanted, smoothstep(0.0, 1.0, 1.0 - maxf(_change_left, 0.0) / _change_length))
