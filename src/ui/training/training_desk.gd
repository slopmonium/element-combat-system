class_name TrainingDesk
extends VBoxContainer
## Everything one can do while training, in rows: choose a foe and call it up, clear the place,
## heal the team, fill its ultimates, and read about past reactions. On a small screen the rows are made for
## fingers, and the log takes the place of the others.

signal spawn_requested(definition: EnemyDefinition, emblem: Emblem.Id)
signal clear_requested
signal restore_requested
signal charge_requested
signal close_requested
signal log_toggled

const HEIGHT := 44.0
const TEXT := 14
const TOUCH_HEIGHT := 62.0
const TOUCH_TEXT := 18

var log: ReactionLog:
	set(value):
		log = value
		_log_page.log = value

var is_log_open: bool:
	get:
		return _log_page.visible

var _is_tight := false
var _room := EnemySpawner.LIMIT
var _archetypes := EnemySpawner.archetypes()
var _top := HBoxContainer.new()
var _kinds := KindChooser.new(_archetypes.map(func(kind: EnemyDefinition) -> String: return kind.called()))
var _emblems := ToggleRow.new(Emblem.COUNT)
var _add := Button.new()
var _care := HBoxContainer.new()
var _charge := Button.new()
var _count_row := HBoxContainer.new()
var _counts: Array[Label] = []
var _log_button := Button.new()
var _log_page := LogPage.new()
var _buttons: Array[Button] = []
var _pad: PadCursor


func _init(pad: PadCursor) -> void:
	_pad = pad
	add_theme_constant_override(&"separation", 10)
	_add_top()
	_add_choices()
	_prepare(_add, "", null, _request)
	_add.theme_type_variation = &"PrimaryButton"
	_add_row(_add, func(_step: int) -> void: _request())
	_add_care()
	_prepare(_charge, "Charge ultimates", Icons.ENERGY, charge_requested.emit)
	_add_row(_charge, func(_step: int) -> void: charge_requested.emit())
	_count_row.add_child(_count_label(true))
	_count_row.add_child(_count_number())
	add_child(_count_row)
	_prepare(_log_button, "Reaction log", Icons.LOG, toggle_log)
	_log_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_log_button.theme_type_variation = &"QuietButton"
	_add_row(_log_button, func(_step: int) -> void: toggle_log())
	_log_page.hide()
	add_child(_log_page)
	show_count(0)
	fit(false)


func fit(is_tight: bool) -> void:
	_is_tight = is_tight
	var height := TOUCH_HEIGHT if is_tight else HEIGHT
	var text := TOUCH_TEXT if is_tight else TEXT
	for button in _buttons:
		button.custom_minimum_size.y = height
		button.add_theme_font_size_override(&"font_size", text if is_tight else 15)
	_kinds.fit(is_tight, height, text)
	_emblems.fit(height, text)
	_top.visible = is_tight
	_count_row.visible = not is_tight
	_make_way()


func show_count(count: int) -> void:
	for label in _counts:
		label.text = "%d / %d" % [count, EnemySpawner.LIMIT]
	_room = EnemySpawner.LIMIT - count
	_name_offer()


func toggle_log() -> void:
	_log_page.visible = not _log_page.visible
	_make_way()
	log_toggled.emit()


func close_log() -> void:
	if is_log_open:
		toggle_log()


## [param height] is what the log takes at least. It grows into whatever is left.
func give_log(height: float) -> void:
	_log_page.custom_minimum_size.y = height
	_log_page.size_flags_vertical = Control.SIZE_EXPAND_FILL


func _make_way() -> void:
	for row: Control in [_kinds, _emblems, _add, _care, _charge]:
		row.visible = not (_is_tight and is_log_open)


func _add_top() -> void:
	_top.add_theme_constant_override(&"separation", 16)
	var title := Label.new()
	title.text = "Training"
	title.theme_type_variation = &"Heading"
	_top.add_child(title)
	_top.add_child(_count_label(false))
	_top.add_child(_count_number())
	var close := _prepare(Button.new(), "", Icons.CLOSE, close_requested.emit)
	close.tooltip_text = "Close"
	close.theme_type_variation = &"QuietButton"
	close.custom_minimum_size.x = TOUCH_HEIGHT
	close.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	close.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top.add_child(close)
	add_child(_top)


func _add_choices() -> void:
	for emblem in Emblem.ALL:
		_emblems.add_choice(EmblemCatalog.name_of(emblem), EmblemIcon.new(emblem))
	_kinds.chosen.connect(func(_index: int) -> void:
		_emblems.pin(Emblem.ALL.find(_kind().emblem))
		_name_offer())
	_emblems.chosen.connect(func(_index: int) -> void: _name_offer())
	_add_row(_kinds, _kinds.step)
	_add_row(_emblems, func(step: int) -> void: _emblems.choose(_emblems.current + step))


func _add_care() -> void:
	var clear := _prepare(Button.new(), "Clear foes", Icons.CLEAR, clear_requested.emit)
	var mend := _prepare(Button.new(), "Heal team", Icons.RESTORE, restore_requested.emit)
	_care.add_theme_constant_override(&"separation", 6)
	_care.add_child(clear)
	_care.add_child(mend)
	_add_row(_care, func(step: int) -> void: (clear if step < 0 else mend).pressed.emit())


func _count_label(is_wide: bool) -> Label:
	var label := Label.new()
	label.text = "Foes here" if is_wide else "Foes"
	label.theme_type_variation = &"Muted"
	if is_wide:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


func _count_number() -> Label:
	var label := Label.new()
	label.theme_type_variation = &"Number"
	_counts.append(label)
	return label


func _add_row(row: Control, step: Callable) -> void:
	add_child(row)
	_pad.add_row(row, step)


func _prepare(button: Button, words: String, icon: Texture2D, on_pressed: Callable) -> Button:
	button.text = words
	button.icon = icon
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(on_pressed)
	_buttons.append(button)
	return button


func _request() -> void:
	if _room > 0:
		spawn_requested.emit(_kind(), _emblem())


func _kind() -> EnemyDefinition:
	return _archetypes[_kinds.current]


func _emblem() -> Emblem.Id:
	return _kind().emblem_for(Emblem.ALL[_emblems.current])


func _name_offer() -> void:
	_add.disabled = _room <= 0
	var many := mini(_kind().numbers(), _room)
	var who := _kind().called() if many == 1 else "%d %s" % [many, _kind().called()]
	_add.text = "No room for more" if _add.disabled else "Add %s of %s" % [who, EmblemCatalog.name_of(_emblem())]
