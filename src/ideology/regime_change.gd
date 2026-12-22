class_name RegimeChange
extends RefCounted
## One transfer of power, and who caused it.

enum Kind { FOUNDING, SUCCESSION, COUP, REVOLT }

var previous: Emblem.Id
var current: Emblem.Id
var credited: Faction.Id


func _init(from: Emblem.Id, to: Emblem.Id, credited_faction: Faction.Id) -> void:
	previous = from
	current = to
	credited = credited_faction


func kind() -> Kind:
	return Emblem.distance(previous, current) as Kind


func kind_name() -> String:
	return (Kind.keys()[kind()] as String).capitalize()
