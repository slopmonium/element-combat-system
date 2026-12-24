class_name PlacesPage
extends VBoxContainer
## The places one can travel to.

signal travel_requested(place: PlaceDefinition)

const TEXT_WIDTH := 640.0


func _ready() -> void:
	add_theme_constant_override(&"separation", 12)
	for place in Journey.all():
		add_child(_row(place, place == Journey.destination()))


func _row(place: PlaceDefinition, is_here: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.theme_type_variation = &"ChoiceRowFocused" if is_here else &"ChoiceRow"
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 18)
	var margin := MarginContainer.new()
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	margin.add_child(row)
	card.add_child(margin)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(_label(place.title, &"Heading"))
	var summary := _label(place.summary, &"Muted")
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.custom_minimum_size.x = TEXT_WIDTH
	texts.add_child(summary)
	row.add_child(texts)
	var go := Button.new()
	go.text = "You are here" if is_here else "Travel"
	go.icon = Icons.PLACES
	go.disabled = is_here
	go.custom_minimum_size = Vector2(150, 44)
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func() -> void: travel_requested.emit(place))
	row.add_child(go)
	return card


func _label(text: String, look: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = look
	return label
