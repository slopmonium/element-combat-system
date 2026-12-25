class_name KindChooser
extends VBoxContainer
## Chooses one kind of foe. With enough room all of them are buttons, otherwise there are two arrows.

signal chosen(index: int)

const IN_A_ROW := 3

var current: int:
	get:
		return _all.current

var _names: PackedStringArray
var _all := ToggleRow.new(IN_A_ROW)
var _one := StepRow.new()


func _init(names: PackedStringArray) -> void:
	_names = names
	for title in names:
		_all.add_choice(title)
	_all.chosen.connect(_on_chosen)
	_one.stepped.connect(step)
	_one.show_name(names[current])
	add_child(_all)
	add_child(_one)


func step(way: int) -> void:
	_all.choose(_all.current + way)


func fit(is_tight: bool, height: float, text: int) -> void:
	_all.visible = not is_tight
	_one.visible = is_tight
	_all.fit(height, text)
	_one.fit(height, text)


func _on_chosen(index: int) -> void:
	_one.show_name(_names[index])
	chosen.emit(index)
