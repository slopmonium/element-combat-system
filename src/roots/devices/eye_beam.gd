class_name EyeBeam
extends Node3D
## What is seen of the gaze of a [WatchingEye]: light on the floor over exactly the ground that it sees,
## a thin veil of it in the air, and what it throws on things around.

const ON_FLOOR := 0.5
const AT_END := 0.28
const IN_AIR := 0.13
## Where along the gaze its lamp hangs, and how high.
const LAMP_AT := 0.55
const LAMP_HIGH := 1.7
const LAMP_REACH := 6.5
const LAMP_STRENGTH := 8.0

var _shape := ImmediateMesh.new()
var _light := OmniLight3D.new()
var _source: Vector3


## [param source] is the middle of the eye.
func _init(source: Vector3) -> void:
	_source = source
	var shown := RoomDevice.seen(_shape, paint())
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shown)
	_light.omni_range = LAMP_REACH
	_light.light_energy = LampStrength.of(LAMP_STRENGTH)
	add_child(_light)


## Clear paint that shines by itself. A colour of the mesh counts too, where it has any.
static func paint() -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	result.cull_mode = BaseMaterial3D.CULL_DISABLED
	result.vertex_color_use_as_albedo = true
	return result


## [param ways] lead to where the gaze ends on the floor, from one side to the other.
func show_gaze(ways: PackedVector3Array, color: Color) -> void:
	_shape.clear_surfaces()
	_shape.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var near := Color(color, ON_FLOOR)
	var far := Color(color, AT_END)
	var air := Color(color, IN_AIR)
	for index in ways.size() - 1:
		var one := ways[index] + Vector3.UP * 0.06
		var other := ways[index + 1] + Vector3.UP * 0.06
		var from := ways[index].normalized() * 0.5 + Vector3.UP * 0.06
		var next := ways[index + 1].normalized() * 0.5 + Vector3.UP * 0.06
		_triangle([from, next, other], [near, near, far])
		_triangle([from, other, one], [near, far, far])
		_triangle([_source, one, other], [air, Color(air, 0.0), Color(air, 0.0)])
	_shape.surface_end()
	_light.position = ways[ways.size() / 2] * LAMP_AT + Vector3.UP * LAMP_HIGH
	_light.light_color = color


func _triangle(corners: Array[Vector3], colors: Array[Color]) -> void:
	for index in 3:
		_shape.surface_set_color(colors[index])
		_shape.surface_add_vertex(corners[index])
