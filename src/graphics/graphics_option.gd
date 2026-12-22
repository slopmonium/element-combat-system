class_name GraphicsOption
extends RefCounted
## One line of the graphics settings: the property it sets, and what that can be set to.

var property: StringName
var title := ""
var hint := ""
var names: PackedStringArray = []
var values: Array = []


func _init(sets: StringName, called: String, explained: String) -> void:
	property = sets
	title = called
	hint = explained


## Adds a choice, cheapest first. One that this renderer lacks is left out.
func offer(name: String, value: Variant, available := true) -> GraphicsOption:
	if available:
		names.append(name)
		values.append(value)
	return self


## Nothing to choose, so nothing to show.
func is_moot() -> bool:
	return values.size() < 2


func index_in(choices: Resource) -> int:
	return maxi(values.find(choices.get(property)), 0)


func select(choices: Resource, index: int) -> void:
	choices.set(property, values[clampi(index, 0, values.size() - 1)])


## Replaces a value this renderer lacks with the best one below it.
func fit(choices: Resource) -> void:
	var wanted: Variant = choices.get(property)
	if wanted in values:
		return
	var best: Variant = values[0]
	for value: Variant in values:
		if value <= wanted:
			best = value
	choices.set(property, best)
