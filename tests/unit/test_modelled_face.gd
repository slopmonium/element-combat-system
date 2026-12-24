extends TestCase
## Faces that are modelled: they have every expression, blink on top of them, and show what
## happens to the figure.

const EXPRESSIONS: Array[StringName] = [&"blink", &"determined", &"smile", &"joy", &"surprised", &"speak"]
const FACED: Array[StringName] = [&"verity", &"isolde"]
const LONG := 2.0 ## seconds, enough for any change of the face


func test_they_have_every_expression() -> void:
	for id in FACED:
		var body := _body_of(id)
		var face := _face_of(body)
		for title in EXPRESSIONS:
			check(face.find_blend_shape_by_name(title) >= 0, "%s: %s" % [id, title])
		body.free()


func test_they_blink_with_any_expression_but_a_laugh() -> void:
	var body := _body_of(FACED[0])
	var face := _face_of(body)
	var shapes := FaceShapes.found_in(body)
	shapes.advance(LONG, FaceShapes.DETERMINED, true)
	check_near(_weight(face, FaceShapes.DETERMINED), 1.0, "Determined")
	check_near(_weight(face, FaceShapes.BLINK), 1.0, "and blinking")
	shapes.advance(LONG, &"joy", true)
	check_near(_weight(face, FaceShapes.BLINK), 0.0, "Laughing eyes are shut already")
	shapes.advance(LONG, FaceShapes.CALM, false)
	for title in EXPRESSIONS:
		check_near(_weight(face, title), 0.0, "Calm without %s" % title)
	body.free()


func test_a_body_without_a_modelled_face_has_no_shapes() -> void:
	var body := Node3D.new()
	body.add_child(MeshInstance3D.new())
	check(FaceShapes.found_in(body) == null, "Nothing to move")
	body.free()


func test_a_face_shows_what_happens() -> void:
	var definition: ActorDefinition = load("res://data/characters/verity.tres")
	var visual: SculptedVisual = definition.visual.instantiate()
	visual.configure(definition, Color.WHITE)
	tree.root.add_child(visual)
	var face := _face_of(visual)
	visual._material._until_blink = 60.0 # one that has begun would still be ending in the middle of the test
	visual.play_action(&"slam", 1.0, [0.5])
	await _pictures(30)
	check(_weight(face, FaceShapes.DETERMINED) > 0.9, "Determined in an action")
	visual.stop_action()
	visual.set_helpless(true)
	await _pictures(30)
	check(_weight(face, FaceShapes.SURPRISED) > 0.9, "Surprised when helpless")
	visual.set_helpless(false)
	visual.pull_face(FaceShapes.GRIN)
	visual._material._until_blink = 0.05 # she would blink now
	var shut := 0.0
	for picture in 10:
		await _pictures(1)
		shut = maxf(shut, _weight(face, FaceShapes.BLINK))
	check_near(shut, 0.0, "Nobody blinks while pulling a face")
	visual.play_defeat()
	await _pictures(60)
	check(_weight(face, FaceShapes.BLINK) > 0.9 and _weight(face, FaceShapes.SURPRISED) < 0.1, "Eyes shut when defeated")
	visual.free()


func _pictures(count: int) -> void:
	for picture in count:
		await tree.process_frame


func _body_of(id: StringName) -> Node3D:
	return (load("res://assets/figures/%s.glb" % id) as PackedScene).instantiate()


func _face_of(body: Node3D) -> MeshInstance3D:
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mesh.get_blend_shape_count() > 0:
			return mesh
	return null


func _weight(face: MeshInstance3D, title: StringName) -> float:
	return face.get_blend_shape_value(face.find_blend_shape_by_name(title))
