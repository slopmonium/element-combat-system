class_name LoosePiece
extends MeshInstance3D
## A piece that has broken off a figure. It flies, comes to rest on the ground, and after a while it is gone.

const GRAVITY := 16.0
## How much of its speed is left after it has hit the ground.
const BOUNCE := 0.28
const SLIDE := 0.45
const RESTING := 0.9 # metres in a second
const LYING := 3.5
## Whatever fell into a pit is out of sight here.
const LOWEST := -40.0
const GOING := 0.6
## How fast it tips over onto its broadest side.
const TIPPING := 14.0
## It is this high above the ground when it lies, as a share of its smallest side.
const THICKNESS := 0.4

var _speed: Vector3
var _spin: Vector3
var _lying := 0.0
var _height: float
var _size: Vector3


func _init(shape: Mesh, paint: Material, speed: Vector3, spin: Vector3) -> void:
	mesh = shape
	material_override = paint
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_speed = speed
	_spin = spin


func _ready() -> void:
	_size = global_basis.get_scale()
	var sides := mesh.get_aabb().size * _size
	_height = minf(sides.x, minf(sides.y, sides.z)) * THICKNESS


func _physics_process(delta: float) -> void:
	if _lying > 0.0:
		_lie(delta)
		return
	_speed.y -= GRAVITY * delta
	global_position += _speed * delta
	if _spin:
		global_basis = Basis(_spin.normalized(), _spin.length() * delta) * global_basis
	if _speed.y > 0.0:
		return
	if global_position.y < LOWEST:
		queue_free()
		return
	var floor_at := Ground.under(self, global_position, 1.0).y + _height if Ground.is_under(self, global_position, 1.0, 2.0) else -INF
	if global_position.y <= floor_at:
		global_position.y = floor_at
		_speed = Vector3(_speed.x * SLIDE, -_speed.y * BOUNCE, _speed.z * SLIDE)
		_spin *= SLIDE
		if _speed.y < RESTING:
			_lying = delta


func _lie(delta: float) -> void:
	_lying += delta
	var gone := clampf((_lying - LYING) / GOING, 0.0, 1.0)
	var turned := global_basis.orthonormalized().get_rotation_quaternion()
	turned = turned.slerp(_flat(turned), minf(TIPPING * delta, 1.0)).normalized()
	global_basis = Basis(turned).scaled_local(_size * maxf(1.0 - gone, 0.001))
	if gone >= 1.0:
		queue_free()


## The nearest way to lie with its thinnest side upright.
func _flat(turned: Quaternion) -> Quaternion:
	var sides := mesh.get_aabb().size
	var thinnest := Vector3.ZERO
	thinnest[sides.min_axis_index()] = 1.0
	var upright := turned * thinnest
	if upright.y < 0.0:
		upright = -upright
	return Quaternion(upright, Vector3.UP) * turned
