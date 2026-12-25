class_name RoomyTeamLayout
extends TeamLayout
## The team page where there is room to explain everything at once: a card for each member, and
## one for each reaction below the wheel. Whoever is pointed at is tried out.

const NEEDED := Vector2(1180, 652)
const SIDE_WIDTH := 428.0
const MARGIN := 18.0
const GAP := 14.0
## How wide a place gets, as a share of the room for all, and of the height.
const WIDEST := Vector2(0.325, 0.42)

var _members: Array[MemberCard] = []
var _reactions: Array[ReactionCard] = []
var _side := VBoxContainer.new()
var _heading := Label.new()
var _undo_key := KeyCap.new()


func _init(plan: TeamPlan) -> void:
	super(plan, NEEDED, WheelMeasures.roomy(), null)


func _ready() -> void:
	_add_members()
	_add_side()
	_add_undo()
	super()


func show_plan(pairs: Array[TeamPair]) -> void:
	var shown := _plan.shown()
	var replaced := _plan.members[_plan.place] if _plan.tried else null
	for index in _members.size():
		var is_chosen := index == _plan.place
		_members[index].describe(shown[index], is_chosen, replaced if is_chosen else null)
	_wheel.show_plan(_plan, pairs)
	for index in _reactions.size():
		_reactions[index].show_pair(pairs[index])
	_heading.text = "Reactions this team can cause"
	if replaced:
		_heading.text = "With %s instead of %s" % [_plan.tried.display_name, replaced.display_name]
	_undo.visible = _plan.can_undo()


func name_keys(device: DeviceMonitor.Device) -> void:
	_undo_key.key = InputPrompts.label(&"menu_undo", device)
	for member in _members:
		member.name_key(InputPrompts.label(&"menu_reorder", device))


func ground_width() -> float:
	return SIDE_WIDTH


func _add_members() -> void:
	for index in Team.SIZE:
		var card := MemberCard.new(index)
		card.pressed.connect(_plan.choose_place.bind(index))
		card.moved.connect(_plan.move)
		card.taken_by.connect(_bring.bind(index))
		_members.append(card)
		add_child(card)


func _add_side() -> void:
	_side.add_theme_constant_override(&"separation", 6)
	add_child(_side)
	_side.add_child(_wheel)
	_wheel.picked.connect(_plan.pick)
	_wheel.regarded.connect(_plan.try_out)
	_heading.theme_type_variation = &"Muted"
	_side.add_child(_heading)
	for pair in Team.SIZE * (Team.SIZE - 1) / 2:
		var card := ReactionCard.new()
		_reactions.append(card)
		_side.add_child(card)


func _add_undo() -> void:
	_undo.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_undo.custom_minimum_size = Vector2(98, 40)
	_undo.pressed.connect(_plan.undo)
	_undo_key.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_undo_key.offset_left = -38.0
	_undo_key.offset_right = -8.0
	_undo.add_child(_undo_key)
	add_child(_undo)


func _arrange() -> void:
	_side.position = Vector2(size.x - SIDE_WIDTH + MARGIN, 0)
	_side.size = Vector2(SIDE_WIDTH - MARGIN * 2.0, size.y)
	_undo.position = _side.position
	var pitch := minf((size.x - SIDE_WIDTH) * WIDEST.x, size.y * WIDEST.y)
	_line_up(pitch, GAP, 0.0, size.y - MARGIN)
	arranged.emit()


func _plates() -> Array[MemberPlate]:
	var result: Array[MemberPlate] = []
	result.assign(_members)
	return result


func _footing() -> float:
	return 26.0
