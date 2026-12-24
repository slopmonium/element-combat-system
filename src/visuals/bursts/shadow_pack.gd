class_name ShadowPack
extends Node3D
## The pack that hides in a pelt. Its wolves pour out in waves, tear through the prey as each
## blow lands, circle it, fall upon it together at the last one, and go home into the pelt.

## Seconds from the pelt to the prey, and from the last blow until the first is home.
const RUSH := 0.56
const FEAST := 0.80
const FORMING := 0.16
const MELTING := 0.22
## Where the wolves of a wave go, in metres to the right of her. The first wave passes the
## camera, which stands before her.
const LANES: Array[Array] = [[-1.4, 0.45, 2.7, -2.5, -0.5], [-1.2, -2.3, -0.5, -3.3], [-1.8, 2.5, -2.9, -0.7]]
## How far from the prey they circle, and how far around they get in a second. They keep to its
## left, because the camera runs along on the right.
const CIRCLE := 2.9
const ASIDE := Vector3(-0.9, 0, 0)
const CIRCLING := 2.3
const BETWEEN_KNOTS := 0.16

var _wolves: Array[ShadowWolf] = []
var _paths: Array[TimedPath] = []
var _chance := RandomNumberGenerator.new()


## [param ground] is where she stood when it began, turned toward the prey. [param pelt] is where
## the pelt is as the first wave leaves it, and [param bites] says when the blows land.
func lay_out(ground: Transform3D, prey: Vector3, pelt: Vector3, bites: PackedFloat32Array) -> void:
	_chance.seed = 11
	for wave in bites.size() - 1:
		var lanes := LANES[wave % LANES.size()]
		for index in lanes.size():
			_wolves.append(ShadowWolf.new(_chance.randf_range(0.74, 0.92), _chance.randf()))
			add_child(_wolves[-1])
			_paths.append(_hunt(ground, prey, pelt, float(lanes[index]), bites[wave] + index * 0.05, bites[-1], _wolves.size()))


## [param pelt] is where the pelt is now.
func show_moment(seconds: float, pelt: Vector3, strength: float) -> void:
	for index in _wolves.size():
		var path := _paths[index]
		if seconds <= path.begins() or seconds >= path.ends():
			_wolves[index].run(pelt, Vector3.ZERO, 0.0)
			continue
		if seconds < path.begins() + FORMING:
			path.begin_at(pelt)
		path.end_at(pelt)
		var formed := ShowPiece.share(seconds, path.begins(), path.begins() + FORMING) * (1.0 - ShowPiece.share(seconds, path.ends() - MELTING, path.ends()))
		var place := path.at(seconds)
		_wolves[index].run(place, path.at(seconds + 0.02) - place if seconds + 0.02 < path.ends() else place - path.at(seconds - 0.02), formed * strength)


func _hunt(ground: Transform3D, prey: Vector3, pelt: Vector3, lane: float, bite: float, feast: float, number: int) -> TimedPath:
	var side := signf(lane)
	var from := ground.affine_inverse() * pelt
	var path := TimedPath.new().through(pelt, bite - RUSH)
	path.through(ground * Vector3(lerpf(from.x, lane, 0.55), 0.75, from.z - 1.1), bite - RUSH + 0.15)
	path.through(_on_ground(ground * Vector3(lane, 0, from.z - 2.7)), bite - RUSH + 0.29)
	path.through(prey + ground.basis * Vector3(lane * 0.42, 0.45, 0.2), bite)
	path.through(_on_ground(prey + ground.basis * Vector3(lane * 0.55 + side * 0.5, 0, -2.4)), bite + 0.2)
	# Around the prey until the last blow, on the side away from the camera.
	var angle := side * 2.4
	var moment := bite + 0.2 + BETWEEN_KNOTS
	while moment < feast - 0.26:
		angle += CIRCLING * BETWEEN_KNOTS
		path.through(_on_ground(prey + ground.basis * (ASIDE + _around(angle, CIRCLE + 0.4 * sin(number * 2.1)))), moment)
		moment += BETWEEN_KNOTS
	path.through(prey + ground.basis * (_around(angle + 0.4, 1.6) + Vector3.UP * 0.6), feast + 0.02 * (number % 3))
	path.through(_on_ground(prey + ground.basis * _around(angle + 1.1, 2.8)), feast + 0.28)
	path.through(_on_ground(prey + ground.basis * _around(side * (1.5 + 0.35 * (number % 3)), 2.8)), feast + 0.54) # home from the sides, not past the lens behind her
	return path.through(pelt, feast + FEAST + 0.035 * (number % 5))


func _on_ground(at: Vector3) -> Vector3:
	return Ground.under(self, at, 1.5, 3.0)


## Seen from the prey: 0 is where she comes from, and more goes to her right.
static func _around(angle: float, far: float) -> Vector3:
	return Vector3(sin(angle), 0, cos(angle)) * far
