class_name OrbitCamera
extends Node3D
## Follows the fielded character from behind, turned by the player, shaken by impacts.

const PITCH_LIMITS := Vector2(-1.15, 0.2)
const FOLLOW_SPEED := 12.0
const SHAKE_DECAY := 7.0
const PUNCH_DECAY := 5.0

@export var look: LookInput
@export var distance := 5.3
@export var focus_height := 1.4

var target: Node3D

var _yaw := 0.0
var _pitch := -0.2
var _shake := 0.0
var _punch := 0.0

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


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


## Narrows the view for a moment, by a share of its width.
func punch(strength: float) -> void:
	_punch = maxf(_punch, strength)


func snap_to(point: Vector3, yaw: float) -> void:
	global_position = point + Vector3.UP * focus_height
	_yaw = yaw


func _place_lens(delta: float) -> void:
	global_basis = Basis.from_euler(Vector3(_pitch, _yaw, 0.0))
	var offset := global_basis.z * distance
	# Slide in rather than dip under the floor.
	var lowest := 0.35 - global_position.y
	if offset.y < lowest:
		offset *= lowest / offset.y
	_lens.global_position = global_position + offset + _shake_offset()
	_shake = move_toward(_shake, 0.0, _shake * SHAKE_DECAY * delta + 0.01 * delta)


func _shake_offset() -> Vector3:
	return global_basis * Vector3(randf_range(-1, 1), randf_range(-1, 1), 0.0) * _shake * 0.12
