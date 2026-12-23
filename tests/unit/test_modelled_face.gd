extends TestCase
## The experiment with a modelled face: it has every expression, blinks on top of them, and moves
## like the figure it was copied from.

const FACED := preload("res://assets/figures/verity_face.glb")
const DRAWN := preload("res://assets/figures/verity.glb")
const EXPRESSIONS: Array[StringName] = [&"blink", &"determined", &"smile", &"joy", &"surprised", &"speak"]
const LONG := 2.0 ## seconds, enough for any change of the face


func test_it_has_every_expression() -> void:
	var body: Node3D = FACED.instantiate()
	var face := _face_mesh(body)
	for title in EXPRESSIONS:
		check(face.find_blend_shape_by_name(title) >= 0, "It can %s" % title)
	body.free()


func test_it_blinks_with_any_expression_but_a_laugh() -> void:
	var body: Node3D = FACED.instantiate()
	var face := _face_mesh(body)
	var shapes := FaceShapes.found_in(body)
	shapes.advance(LONG, &"determined", true)
	check_near(_weight(face, &"determined"), 1.0, "Determined")
	check_near(_weight(face, &"blink"), 1.0, "and blinking")
	shapes.advance(LONG, &"joy", true)
	check_near(_weight(face, &"blink"), 0.0, "Laughing eyes are shut already")
	shapes.advance(LONG, FaceShapes.CALM, false)
	for title in EXPRESSIONS:
		check_near(_weight(face, title), 0.0, "Calm without %s" % title)
	body.free()


func test_a_drawn_face_has_no_shapes() -> void:
	var body: Node3D = DRAWN.instantiate()
	check(FaceShapes.found_in(body) == null, "Nothing to move")
	body.free()


func _face_mesh(body: Node3D) -> MeshInstance3D:
	return body.find_children("*_face_head", "MeshInstance3D", true, false)[0]


func _weight(face: MeshInstance3D, title: StringName) -> float:
	return face.get_blend_shape_value(face.find_blend_shape_by_name(title))
