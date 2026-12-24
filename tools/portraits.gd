extends SceneTree
## Takes the portraits the interface shows of the characters, from the figures themselves:
##   godot --path . --rendering-method gl_compatibility --script res://tools/portraits.gd -- [ids]
## Without ids it takes everybody. Look at the pictures: it can catch somebody blinking.
## It needs a display. Run it again after changing how somebody looks. A new character needs a
## line in FACES, and the picture in the "portrait" of their file.

const FOLDER := "res://assets/portraits"
const SIDE := 192
const SETTLING := 40 # pictures until hair hangs still

## The middle of the face, to the right and up in metres, and how far the picture reaches from it.
const FACES: Dictionary[StringName, Vector3] = {
	&"verity": Vector3(0.017, 1.543, 0.154), &"oma": Vector3(0.0, 1.545, 0.16), &"rusk": Vector3(0.031, 1.377, 0.185),
	&"ember": Vector3(0.017, 1.535, 0.154), &"wren": Vector3(0.0, 1.526, 0.167), &"isolde": Vector3(0.0, 1.563, 0.154),
}


var _studio := SubViewport.new()
var _lens := Camera3D.new()


func _initialize() -> void:
	_take_all.call_deferred()


func _take_all() -> void:
	_furnish()
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var wanted := OS.get_cmdline_user_args()
	for character in Roster.all():
		if wanted and not String(character.id) in wanted:
			continue
		var picture := await _take(character)
		var error := picture.save_png("%s/%s.png" % [FOLDER, character.id])
		print("%s: %s" % [character.id, error_string(error)])
	quit()


func _furnish() -> void:
	_studio.size = Vector2i.ONE * SIDE * 3
	_studio.transparent_bg = true
	_studio.own_world_3d = true
	_studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_studio)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 35, 0)
	sun.add_to_group(SunProbe.SUN)
	_studio.add_child(sun)
	var air := Environment.new()
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color(0.75, 0.72, 0.85)
	air.ambient_light_energy = 0.8
	var world := WorldEnvironment.new()
	world.environment = air
	_studio.add_child(world)
	_lens.projection = Camera3D.PROJECTION_PERSPECTIVE
	_lens.fov = 11.0
	_studio.add_child(_lens)
	_lens.make_current()


func _take(character: CharacterDefinition) -> Image:
	var scene: PackedScene = character.visual if character.visual else load("res://scenes/figure_visual.tscn")
	var figure: ActorVisual = scene.instantiate()
	_studio.add_child(figure)
	figure.configure(character, EmblemCatalog.color_of(character.emblem))
	figure.rotation_degrees.y = 180.0 + character.turn
	var face := FACES[character.id]
	_lens.position = Vector3(face.x, face.y, face.z / tan(deg_to_rad(_lens.fov) / 2.0))
	for picture in SETTLING:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture := _studio.get_texture().get_image()
	picture.resize(SIDE, SIDE, Image.INTERPOLATE_LANCZOS)
	figure.free()
	return picture
