class_name LightPillars
extends Node3D
## A ring of pillars made of light, which rise out of the ground one after the other from the
## back to the front, and crumble again.

const LIGHT := preload("res://assets/shaders/effects/solid_light.gdshader")
const COUNT := 12
const HEIGHT := 6.4
const RISING := 0.34
## Seconds between the first and the last.
const PROCESSION := 0.34
## How uneven the ground may be before a pillar has nowhere to stand.
const STEP := 3.0

static var _shape: ArrayMesh

var _pillars: Array[ShowPiece] = []
var _feet: PackedVector3Array = []
var _delays: PackedFloat32Array = []


## Call in the tree. [param middle] faces away from the pillars that rise first.
func put_up(middle: Transform3D, radius: float, color: Color, deep: Color) -> void:
	if _shape == null:
		_shape = _pillar_mesh()
	for index in COUNT:
		var angle := (index + 0.5) * TAU / COUNT
		var spot := middle * (Vector3(sin(angle), 0.0, cos(angle)) * radius)
		if not Ground.is_under(self, spot, STEP, STEP):
			continue
		var pillar := ShowPiece.new(_shape, LIGHT).with(&"color", color).with(&"deep", deep).with(&"tall", HEIGHT)
		pillar.visible = false
		add_child(pillar)
		pillar.global_transform = Transform3D(middle.basis.rotated(Vector3.UP, angle), spot)
		_pillars.append(pillar)
		_feet.append(Ground.under(self, spot, STEP, STEP))
		_delays.append((1.0 - cos(angle)) / 2.0 * PROCESSION)


## [param raised] are the seconds since the first began to rise. [param gone] is how much of
## them has crumbled, from 0 to 1.
func show_moment(raised: float, flare: float, gone: float) -> void:
	for index in _pillars.size():
		var share := clampf((raised - _delays[index]) / RISING, 0.0, 1.0)
		var pillar := _pillars[index]
		pillar.visible = share > 0.0 and gone < 1.0
		var up: float = Tween.interpolate_value(0.0, 1.0, share, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
		pillar.global_position = _feet[index] + Vector3.UP * (up - 1.0) * HEIGHT
		pillar.with(&"flare", maxf(flare, 1.0 - share)).with(&"gone", gone)


static func _pillar_mesh() -> ArrayMesh:
	const PLAIN := Color(0.85, 0.0, 0.0)
	const BRIGHT := Color(1.0, 0.0, 0.0)
	const GROOVED := Color(0.8, 1.0, 0.0)
	var part := PartMesh.new()
	part.box(Vector3(1.24, 0.9, 1.24), PLAIN, Vector3(0, -0.05, 0))
	part.cone(0.50, 0.60, 0.22, BRIGHT, Vector3(0, 0.50, 0))
	part.loft([[0.60, 0.44, 0.44], [2.4, 0.43, 0.43], [5.35, 0.35, 0.35]], GROOVED, 20)
	part.cone(0.46, 0.36, 0.12, BRIGHT, Vector3(0, 5.41, 0))
	part.cone(0.62, 0.42, 0.34, PLAIN, Vector3(0, 5.64, 0))
	part.box(Vector3(1.30, 0.26, 1.30), BRIGHT, Vector3(0, 5.94, 0))
	part.cone(0.0, 0.26, 0.42, BRIGHT, Vector3(0, 6.26, 0))
	return part.mesh()
