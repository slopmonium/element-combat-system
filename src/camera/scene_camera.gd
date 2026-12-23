class_name SceneCamera
extends Node
## Plays a [CameraScene] through the player's own lens and hands it back afterwards. It has to
## come after the [OrbitCamera] in the tree, which places the lens first.

signal began
signal ended

## Farther around the character than this, in degrees, the way back is a cut.
const WIDEST_SWING := 80.0

@export var camera: OrbitCamera
@export var lens: Camera3D

## Whom the scene is about while one plays, or null.
var subject: Node3D:
	get:
		return _stage.subject if is_playing() and _stage.is_standing() else null

## Whether nobody may stand between the lens and the subject.
var is_alone: bool:
	get:
		return is_playing() and _seen != null and _scene.shots[_scene.shot_at(_seconds)].alone

var _scene: CameraScene
var _stage: CameraStage
var _framer: ShotFramer
var _clock: Callable
var _seconds := 0.0
var _seen: CameraView # null while a shot had no room
var _return_length := 1.0
var _returning := 0.0 # seconds left on the way back


## [param clock] tells how many seconds of the scene have passed, so that the scene keeps up
## with whatever it shows.
func play(scene: CameraScene, stage: CameraStage, clock: Callable) -> void:
	_scene = scene
	_stage = stage
	_framer = ShotFramer.new(stage)
	_clock = clock
	_seconds = -0.001
	_seen = null
	_returning = 0.0
	camera.turnable = false
	began.emit()


## Ends the scene early. The view goes back from wherever it is.
func stop() -> void:
	if not is_playing():
		return
	_return_length = maxf(_scene.hand_back, 0.01)
	_returning = _return_length
	_scene = null
	camera.turnable = true
	ended.emit()


func is_playing() -> bool:
	return _scene != null


func _process(delta: float) -> void:
	if is_playing():
		_advance()
	if is_playing():
		_show_shot()
	elif _returning > 0.0 and _seen:
		_returning -= delta
		_go_back()


func _advance() -> void:
	var now: float = _clock.call()
	if not _stage.is_standing() or now >= _scene.length():
		stop()
		return
	for jolt in _scene.jolts:
		if jolt.time > _seconds and jolt.time <= now:
			camera.shake(jolt.rumble)
			if not jolt.shove.is_zero_approx():
				camera.shove(_stage.way(jolt.shove), jolt.shove.length())
	_seconds = now


func _show_shot() -> void:
	var index := _scene.shot_at(_seconds)
	var shot := _scene.shots[index]
	_seen = _framer.view(shot, _seconds)
	if _seen == null:
		return # the player's own view stays
	var share := (_seconds - shot.from) / shot.blend if shot.blend > 0.0 else 1.0
	if share < 1.0:
		var before := _framer.view(_scene.shots[index - 1], _seconds) if index > 0 else CameraView.of(lens)
		if before:
			_seen = before.blended(_seen, smoothstep(0.0, 1.0, share), _stage.chest())
	_seen.shaken(camera.shaking).show_on(lens)


func _go_back() -> void:
	var own := CameraView.of(lens)
	var middle := camera.global_position
	if _seen.swing_to(own, middle) > WIDEST_SWING:
		_returning = 0.0
		return
	var share := smoothstep(0.0, 1.0, 1.0 - maxf(_returning, 0.0) / _return_length)
	_seen.blended(own, share, middle).show_on(lens)
