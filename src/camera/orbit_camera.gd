class_name OrbitCamera
extends Node3D
## Follows the fielded character from behind, turned by the player, shaken by impacts. It
## comes closer where a wall or the ground is in the way.

const PITCH_LIMITS := Vector2(-1.15, 0.2)
const FOLLOW_SPEED := 12.0
const PUNCH_DECAY := 5.0
## How fast it backs off again once nothing is in the way.
const BACK_OFF := 3.5

@export var look: LookInput
@export var distance := 5.3
@export var focus_height := 1.4

var target: Node3D

var _yaw := 0.0
var _pitch := -0.2
var _shake := CameraShake.new()
## The view keeps shaking while a blow freezes the world.
var _shake_time := Stopwatch.new()
var _punch := 0.0
var _reach := 0.0

@onready var _lens: Camera3D = $Lens
@onready var _view := _lens.fov


func _process(delta: float) -> void:
	var turn := look.take(delta)
	_yaw = wrapf(_yaw - turn.x, -PI, PI)
	_pitch = clampf(_pitch - turn.y, PITCH_LIMITS.x, PITCH_LIMITS.y)
	if is_instance_valid(target):
		var focus := target.get_global_transform_interpolated().origin + Vector3.UP * focus_height
		global_position = global_position.lerp(focus, 1.0 - exp(-FOLLOW_SPEED * delta))
	_place_lens(delta)
	_punch = move_toward(_punch, 0.0, _punch * PUNCH_DECAY * delta + 0.01 * delta)
	_lens.fov = _view * (1.0 - _punch)


## Turns a stick direction into a world direction as seen from the camera.
func flat_direction(stick: Vector2) -> Vector3:
	return Vector3(stick.x, 0.0, stick.y).rotated(Vector3.UP, _yaw)


## Shakes the view. 1 is a heavy blow.
func shake(strength: float) -> void:
	_shake.rumble(strength)


## Knocks the view aside, the way a blow goes in the world.
func shove(direction: Vector3, strength: float) -> void:
	_shake.shove(direction, strength)


## Narrows the view for a moment, by a share of its width.
func punch(strength: float) -> void:
	_punch = maxf(_punch, strength)


func snap_to(point: Vector3, yaw: float) -> void:
	global_position = point + Vector3.UP * focus_height
	_reach = distance
	_yaw = yaw


func _place_lens(delta: float) -> void:
	global_basis = Basis.from_euler(Vector3(_pitch, _yaw, 0.0))
	var free := ClearView.reach(self, global_position, global_basis.z, distance)
	_reach = minf(free, lerpf(_reach, free, 1.0 - exp(-BACK_OFF * delta)))
	_shake.advance(_shake_time.lap())
	_lens.global_position = global_position + global_basis.z * _reach + _shake.offset
	_lens.rotation_degrees = _shake.turn
