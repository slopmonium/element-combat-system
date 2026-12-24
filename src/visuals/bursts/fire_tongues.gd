class_name FireTongues
extends Node3D
## Flames that shoot out of the ground at given places, one after the other, and sink back.

const WIDTH := 0.62
const HEIGHT := 4.2
const RISING := 0.13
const BURNING := 0.62
## In seconds: how unequal they are in when they begin.
const UNEVEN := 0.12

static var _shape: ArrayMesh

var _flames: Array[ShowPiece] = []
var _feet: PackedVector3Array = []
var _delays: PackedFloat32Array = []
var _sizes: PackedFloat32Array = []


## Call in the tree. They come [param delay] seconds after the first of all.
func place(spots: PackedVector3Array, delay: float, size: float, color: Color) -> void:
	if _shape == null:
		_shape = ProjectileLook.ribbon(WIDTH, HEIGHT)
	var chance := RandomNumberGenerator.new()
	chance.seed = spots.size()
	for spot in spots:
		var flame := ShowPiece.new(_shape, ProjectileLook.COMET).with(&"color", color)
		flame.visible = false
		add_child(flame)
		_flames.append(flame)
		_feet.append(spot)
		_delays.append(delay + chance.randf() * UNEVEN)
		_sizes.append(size * chance.randf_range(0.6, 1.3))


## [param since] are the seconds since the first began.
func show_moment(since: float) -> void:
	for index in _flames.size():
		var age := since - _delays[index]
		var flame := _flames[index]
		flame.visible = age > 0.0 and age < BURNING
		if not flame.visible:
			continue
		var up := 1.0 - pow(1.0 - minf(age / RISING, 1.0), 3.0)
		var left := 1.0 - ShowPiece.share(age, BURNING * 0.45, BURNING)
		var size := _sizes[index]
		var upright := Basis(Vector3.RIGHT, -PI / 2.0) # the tail lies along +Z by itself
		flame.global_transform = Transform3D(upright.scaled_local(Vector3(size * sqrt(left), size, size * up * lerpf(0.35, 1.0, left))), _feet[index])
