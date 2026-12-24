class_name TeamWheel
extends Control
## The wheel of emblems with everybody in their emblem's place. The team is a triangle on it,
## and each side is the reaction that the two at its ends can cause.

signal picked(character: CharacterDefinition)
## Someone is pointed at, or null.
signal regarded(character: CharacterDefinition)
## The name of a reaction was pressed.
signal asked(pair: TeamPair)

## How far the stick has to be tilted to point at someone.
const TILT := 0.6

## How wide a side of the triangle is, for each family.
const WIDTHS: Dictionary[ReactionDefinition.Family, float] = {
	ReactionDefinition.Family.ACCORD: 2.0, ReactionDefinition.Family.TENSION: 3.5, ReactionDefinition.Family.SCHISM: 6.0,
}

## Who comes next on the directional pad and the arrow keys: from everyone the one to the left,
## above, to the right and below. Nobody leads out of the wheel.
const NEIGHBOURS: Dictionary[Emblem.Id, Array] = {
	Emblem.Id.CROWN: [Emblem.Id.VEIL, Emblem.Id.CROWN, Emblem.Id.CRADLE, Emblem.Id.TORCH],
	Emblem.Id.CRADLE: [Emblem.Id.VEIL, Emblem.Id.CROWN, Emblem.Id.CRADLE, Emblem.Id.FANG],
	Emblem.Id.FANG: [Emblem.Id.SWIFT, Emblem.Id.CRADLE, Emblem.Id.FANG, Emblem.Id.TORCH],
	Emblem.Id.TORCH: [Emblem.Id.SWIFT, Emblem.Id.CROWN, Emblem.Id.FANG, Emblem.Id.TORCH],
	Emblem.Id.SWIFT: [Emblem.Id.SWIFT, Emblem.Id.VEIL, Emblem.Id.FANG, Emblem.Id.TORCH],
	Emblem.Id.VEIL: [Emblem.Id.VEIL, Emblem.Id.CROWN, Emblem.Id.CRADLE, Emblem.Id.SWIFT],
}

var _portraits: Dictionary[CharacterDefinition, WheelPortrait] = {}
var _pairs: Array[TeamPair] = []
var _tags: Array[ReactionTag] = []
var _measures: WheelMeasures


func _init(characters: Array[CharacterDefinition], measures: WheelMeasures) -> void:
	_measures = measures
	custom_minimum_size = measures.wanted
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in Team.SIZE * (Team.SIZE - 1) / 2:
		var tag := ReactionTag.new()
		tag.pressed.connect(_on_name_pressed)
		_tags.append(tag)
		add_child(tag) # before the portraits, which come first where both could be meant
	for character in characters:
		var portrait := WheelPortrait.new(character, measures)
		portrait.pressed.connect(picked.emit.bind(character))
		portrait.mouse_entered.connect(regarded.emit.bind(character))
		portrait.mouse_exited.connect(regarded.emit.bind(null))
		portrait.focus_entered.connect(regarded.emit.bind(character))
		portrait.focus_exited.connect(regarded.emit.bind(null))
		portrait.gui_input.connect(_on_portrait_input.bind(portrait))
		_portraits[character] = portrait
		add_child(portrait)
	_join_neighbours()
	resized.connect(_arrange)
	_arrange()


func show_plan(plan: TeamPlan, pairs: Array[TeamPair]) -> void:
	_pairs = pairs
	var shown := plan.shown()
	for character in _portraits:
		_portraits[character].show_state(plan.members.find(character) + 1, character in shown)
	_arrange_tags()
	queue_redraw()


## [param quietly] is without showing it, until a key moves the focus on.
func focus_on(character: CharacterDefinition, quietly := false) -> void:
	_portraits[character].grab_focus(quietly)


func _arrange() -> void:
	for character in _portraits:
		_portraits[character].position = size / 2.0 + _measures.portrait_rect(character.emblem).position
	_arrange_tags()


func _arrange_tags() -> void:
	for index in _pairs.size():
		_tags[index].show_pair(_pairs[index], _measures, size / 2.0)


## What a finger may hit overlaps where two names lie close together, so the nearer one counts.
func _on_name_pressed() -> void:
	var nearest := _tags[0]
	for tag in _tags:
		if tag.pointer_distance() < nearest.pointer_distance():
			nearest = tag
	asked.emit(nearest.pair)


func _join_neighbours() -> void:
	const SIDES: Array[Side] = [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]
	var by_emblem: Dictionary[Emblem.Id, WheelPortrait] = {}
	for character in _portraits:
		by_emblem[character.emblem] = _portraits[character]
	for emblem in by_emblem:
		for side in SIDES:
			var next: WheelPortrait = by_emblem.get(NEIGHBOURS[emblem][side], by_emblem[emblem])
			by_emblem[emblem].set_focus_neighbor(side, by_emblem[emblem].get_path_to(next))


## The stick points straight at someone. The other keys go from one to the next.
func _on_portrait_input(event: InputEvent, portrait: WheelPortrait) -> void:
	var tilt := event as InputEventJoypadMotion
	if tilt == null or not tilt.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		return
	portrait.accept_event()
	var toward := Vector2(Input.get_joy_axis(tilt.device, JOY_AXIS_LEFT_X), Input.get_joy_axis(tilt.device, JOY_AXIS_LEFT_Y))
	if toward.length() < TILT:
		return
	for character in _portraits:
		if character.emblem == Emblem.nearest(toward) and not _portraits[character].has_focus():
			focus_on(character)


func _draw() -> void:
	var centre := size / 2.0
	WheelPainter.draw_disc(self, centre, _measures.radius, Arcane.CARD)
	WheelPainter.draw_outline(self, centre, _measures.radius, Arcane.INPUT, 1.5)
	for pair in _pairs:
		var from := centre + Emblem.direction(pair.first) * _measures.radius
		var to := centre + Emblem.direction(pair.second) * _measures.radius
		var width := WIDTHS[pair.reaction.family()]
		if pair.is_new:
			draw_dashed_line(from, to, Arcane.FOREGROUND, width, 10.0, true, true)
		else:
			draw_line(from, to, pair.ink(), width, true)
