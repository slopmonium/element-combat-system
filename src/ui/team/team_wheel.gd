class_name TeamWheel
extends Control
## The wheel of emblems with everybody in their emblem's place. The team is a triangle on it,
## and each side is the reaction that the two at its ends can cause.

signal picked(character: CharacterDefinition)
## Someone is pointed at, or null.
signal regarded(character: CharacterDefinition)

const RADIUS := 156.0
const WANTED := Vector2(392, 396)
const LABEL_HEIGHT := 24.0
const LABEL_SIZE := 13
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


func _init(characters: Array[CharacterDefinition]) -> void:
	custom_minimum_size = WANTED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for character in characters:
		var portrait := WheelPortrait.new(character)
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
	queue_redraw()


## [param quietly] is without showing it, until a key moves the focus on.
func focus_on(character: CharacterDefinition, quietly := false) -> void:
	_portraits[character].grab_focus(quietly)


## Where a portrait lies, measured from the middle of the wheel.
static func portrait_rect(emblem: Emblem.Id) -> Rect2:
	return Rect2(Emblem.direction(emblem) * RADIUS - Vector2(WheelPortrait.SIZE.x / 2.0, 40.0), WheelPortrait.SIZE)


## Where the name of a reaction lies, measured from the middle of the wheel. Between
## neighbours it keeps outside of them, otherwise it keeps away from whoever stands between.
static func label_rect(a: Emblem.Id, b: Emblem.Id, words: String) -> Rect2:
	var middle := (Emblem.direction(a) + Emblem.direction(b)) / 2.0 * RADIUS
	middle *= 1.18 if Emblem.distance(a, b) == 1 else 0.82
	var wide := Arcane.SANS_STRONG.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE).x + 18.0
	return Rect2(middle - Vector2(wide, LABEL_HEIGHT) / 2.0, Vector2(wide, LABEL_HEIGHT))


func _arrange() -> void:
	for character in _portraits:
		_portraits[character].position = size / 2.0 + portrait_rect(character.emblem).position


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
	WheelPainter.draw_disc(self, centre, RADIUS, Arcane.CARD)
	WheelPainter.draw_outline(self, centre, RADIUS, Arcane.INPUT, 1.5)
	for pair in _pairs:
		var from := centre + Emblem.direction(pair.first) * RADIUS
		var to := centre + Emblem.direction(pair.second) * RADIUS
		var width := WIDTHS[pair.reaction.family()]
		if pair.is_new:
			draw_dashed_line(from, to, Arcane.FOREGROUND, width, 10.0, true, true)
		else:
			draw_line(from, to, _ink(pair), width, true)
	for pair in _pairs:
		var words := pair.reaction.display_name
		var label := label_rect(pair.first, pair.second, words)
		label.position += centre
		ArcanePaint.box(self, label, Arcane.BACKGROUND, _ink(pair), Arcane.RADIUS_SMALL)
		ArcanePaint.text(self, Arcane.SANS_STRONG, label.get_center(), words, LABEL_SIZE, Arcane.FOREGROUND, ArcanePaint.CENTRE)


static func _ink(pair: TeamPair) -> Color:
	return Arcane.FOREGROUND if pair.is_new else Arcane.MUTED_FOREGROUND.darkened(0.25)
