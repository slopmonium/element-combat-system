class_name GameLoader
extends Node
## The first scene of all: opens the game behind a loading screen.
##
## The game's root may have [code]preparations() -> Array[LoadingStep][/code]. They are taken
## while the game stands still in the background.

## Where the bar stands once the scene is built, as a share of what is left.
const SCENE_DONE := 0.12
## Nobody sees the world yet, so it is drawn this small, which is quicker.
const SMALL := 0.25

@export_file("*.tscn") var game_path := ""
@export var screen: LoadingScreen


func _ready() -> void:
	# Before the first picture, while a web page's own bar still moves: once pictures are
	# drawn, reading scripts takes a browser half a second longer.
	var packed := load(game_path) as PackedScene
	var start := PageProgress.share()
	screen.show_progress(start, Journey.destination().caption)
	await _pictures(2)
	var game := packed.instantiate()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	add_sibling(game)
	get_parent().move_child(self, -1) # input reaches the loading screen first
	if game.has_method(&"preparations"):
		await _prepare(game.call(&"preparations"), lerpf(start, 1.0, SCENE_DONE))
	game.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().current_scene = game
	await screen.leave()
	queue_free()


func _prepare(steps: Array[LoadingStep], from: float) -> void:
	var sequence := LoadingSequence.new(get_tree())
	sequence.progressed.connect(screen.show_progress)
	var sharpness := get_viewport().scaling_3d_scale
	get_viewport().scaling_3d_scale = SMALL
	await sequence.run(steps, from, 1.0)
	get_viewport().scaling_3d_scale = sharpness
	await _pictures(2)


func _pictures(count: int) -> void:
	for picture in count:
		await get_tree().process_frame
