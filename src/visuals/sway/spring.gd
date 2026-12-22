class_name Spring
extends RefCounted
## A value that swings after its target and settles.

const LONGEST_STEP := 1.0 / 60.0

var value := Vector3.ZERO
var speed := Vector3.ZERO

var _stiffness: float
var _damping: float


## [param frequency] is swings per second. [param settling] is 1 for no overshoot at all.
func _init(frequency: float, settling: float) -> void:
	_stiffness = pow(TAU * frequency, 2.0)
	_damping = 2.0 * settling * TAU * frequency


func follow(target: Vector3, delta: float) -> Vector3:
	var left := minf(delta, 0.1)
	while left > 0.0:
		var step := minf(left, LONGEST_STEP)
		speed += ((target - value) * _stiffness - speed * _damping) * step
		value += speed * step
		left -= step
	return value
