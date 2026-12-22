class_name TeamPage
extends VBoxContainer
## Pick three characters, in order.

signal team_chosen(definitions: Array[CharacterDefinition])
signal restore_requested

var _roster := Roster.all()
var _picked: Array[CharacterDefinition] = Roster.starting_team()
var _cards: Dictionary[StringName, Button] = {}
var _apply := Button.new()


func _ready() -> void:
	add_theme_constant_override(&"separation", 12)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override(&"h_separation", 12)
	grid.add_theme_constant_override(&"v_separation", 12)
	add_child(grid)
	for character in _roster:
		var card := _card(character)
		_cards[character.id] = card
		grid.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	_apply.icon = Icons.TEAM
	_apply.custom_minimum_size.y = 44
	_apply.pressed.connect(func() -> void: team_chosen.emit(_picked.duplicate()))
	row.add_child(_apply)
	var restore := Button.new()
	restore.text = "Heal and recharge"
	restore.icon = Icons.RESTORE
	restore.custom_minimum_size.y = 44
	restore.pressed.connect(func() -> void: restore_requested.emit())
	row.add_child(restore)
	add_child(row)
	_refresh()


func _card(character: CharacterDefinition) -> Button:
	var card := Button.new()
	card.toggle_mode = true
	card.custom_minimum_size = Vector2(304, 128)
	card.pressed.connect(_toggle.bind(character))
	var icon := EmblemIcon.new(character.emblem, 44.0)
	icon.position = Vector2(13, 13)
	card.add_child(icon)
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.scroll_active = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_left = 70
	label.offset_top = 11
	label.offset_right = -8
	label.add_theme_font_size_override(&"normal_font_size", 14)
	var color := EmblemCatalog.color_of(character.emblem).lightened(0.1).to_html(false)
	label.text = "[font_size=17][i]%s[/i][/font_size]\n[color=#%s]%s[/color]\n[color=#%s]%s[/color]" % [character.full_name(), color, EmblemCatalog.name_of(character.emblem), Arcane.MUTED_FOREGROUND.to_html(false), character.summary]
	card.add_child(label)
	return card


func _toggle(character: CharacterDefinition) -> void:
	if character in _picked:
		_picked.erase(character)
	else:
		_picked.append(character)
		if _picked.size() > Team.SIZE:
			_picked.pop_front()
	_refresh()


func _refresh() -> void:
	for character in _roster:
		_cards[character.id].set_pressed_no_signal(character in _picked)
	var missing := Team.SIZE - _picked.size()
	_apply.disabled = missing > 0
	_apply.text = "Field this team" if missing == 0 else "Pick %d more" % missing
