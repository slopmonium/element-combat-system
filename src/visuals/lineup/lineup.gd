class_name Lineup
extends Node3D
## The team standing side by side in the world, while the player puts it together. It has a
## lens of its own, and whoever fights is out of the picture meanwhile.

## Metres between two figures.
const SPACING := 1.06

## What does not show meanwhile.
@export var others: Array[Node3D] = []
## For whoever has no scene of their own.
@export var fallback_visual: PackedScene

## Who may be asked for next. They get ready one by one, so that trying one out never waits.
var understudies: Array[CharacterDefinition] = []

var _figures: Dictionary[CharacterDefinition, ActorVisual] = {}
var _lens := Camera3D.new()
var _ring := ChoiceRing.new()
var _lens_before: Camera3D
var _hidden: Array[Node3D] = []


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	_lens.fov = 25.0
	_lens.far = 900.0
	add_child(_lens)
	add_child(_ring)


func _process(_delta: float) -> void:
	for character in understudies:
		if not _figures.has(character):
			_figure_of(character)
			return


## Shows [param cast] from left to right, the one at [param chosen] marked. [param feet] is
## where they stand on the screen, as shares of its size.
func present(cast: Array[CharacterDefinition], chosen: int, feet: PackedVector2Array) -> void:
	_take_over()
	for character in _figures:
		_show_figure(_figures[character], character in cast)
	for index in cast.size():
		var figure := _figure_of(cast[index])
		figure.position = _spot(index, cast.size())
		_show_figure(figure, true)
	_ring.position = _spot(chosen, cast.size())
	var view := get_viewport().get_visible_rect().size
	_lens.position = LineupFraming.lens_position(feet, SPACING * (cast.size() - 1), view.x / view.y, _lens.fov)


func dismiss() -> void:
	if not visible:
		return
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	for other in _hidden:
		other.show()
	_hidden.clear()
	if is_instance_valid(_lens_before):
		_lens_before.make_current()


func _take_over() -> void:
	if visible:
		return
	show()
	process_mode = Node.PROCESS_MODE_ALWAYS # the fight stands still, but their hair does not
	_lens_before = get_viewport().get_camera_3d()
	_lens.make_current()
	for other in others:
		if other.visible:
			other.hide()
			_hidden.append(other)


## Whoever is out of the picture costs nothing.
func _show_figure(figure: ActorVisual, is_shown: bool) -> void:
	figure.visible = is_shown
	figure.process_mode = Node.PROCESS_MODE_INHERIT if is_shown else Node.PROCESS_MODE_DISABLED


func _spot(index: int, count: int) -> Vector3:
	return Vector3((index - (count - 1) / 2.0) * SPACING, 0.0, 0.0)


func _figure_of(character: CharacterDefinition) -> ActorVisual:
	if not _figures.has(character):
		var scene := character.visual if character.visual else fallback_visual
		var figure: ActorVisual = scene.instantiate()
		add_child(figure)
		figure.configure(character, EmblemCatalog.color_of(character.emblem))
		figure.rotation_degrees.y = 180.0 + character.turn
		_show_figure(figure, false)
		_figures[character] = figure
	return _figures[character]
