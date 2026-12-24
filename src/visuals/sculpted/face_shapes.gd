class_name FaceShapes
extends RefCounted
## The expressions of a modelled face, which are blend shapes of its mesh. It changes from one
## to the next in a moment, and blinks on top of any of them.

const BLINK := &"blink"
const CALM := &""
const DETERMINED := &"determined"
const SURPRISED := &"surprised"
const GRIN := &"grin"
## Blowing gently, with closed eyes.
const BREATH := &"breath"
const SMILE := &"smile"
## How much of a change happens in a second.
const LID_SPEED := 22.0
const FACE_SPEED := 9.0
## Expressions whose lids are shut already.
const SHUT: Array[StringName] = [&"joy", BREATH]

var _mesh: MeshInstance3D
var _shapes: Dictionary[StringName, int] = {}
var _weights: Dictionary[StringName, float] = {}


func _init(mesh: MeshInstance3D) -> void:
	_mesh = mesh
	for index in mesh.get_blend_shape_count():
		var title := StringName((mesh.mesh as ArrayMesh).get_blend_shape_name(index))
		_shapes[title] = index
		_weights[title] = 0.0


## Null if nothing in [param body] has a face of this kind.
static func found_in(body: Node3D) -> FaceShapes:
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mesh.get_blend_shape_count() > 0:
			return FaceShapes.new(mesh)
	return null


func advance(delta: float, expression: StringName, eyes_closed: bool) -> void:
	for title in _shapes:
		var wanted := 1.0 if title == expression else 0.0
		var speed := FACE_SPEED
		if title == BLINK:
			wanted = 1.0 if expression == BLINK or (eyes_closed and expression not in SHUT) else 0.0
			speed = LID_SPEED
		var weight := move_toward(_weights[title], wanted, speed * delta)
		if weight != _weights[title]:
			_weights[title] = weight
			_mesh.set_blend_shape_value(_shapes[title], smoothstep(0.0, 1.0, weight))
