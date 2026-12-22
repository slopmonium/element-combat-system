class_name LawBook
extends RefCounted
## Works out what the ruling law gives to someone, from where they stand on the wheel.

const NEIGHBOUR_SHARE := 0.5
const OPPOSITE_MODIFIERS: Dictionary[Stat.Id, float] = { Stat.Id.DAMAGE: -0.2 }

var _laws: Dictionary[Emblem.Id, LawDefinition] = {}


func _init(laws: Array[LawDefinition] = []) -> void:
	for law in laws:
		_laws[law.emblem] = law


func law_of(emblem: Emblem.Id) -> LawDefinition:
	return _laws.get(emblem)


func modifiers_for(follower: Emblem.Id, ruler: Emblem.Id) -> Dictionary[Stat.Id, float]:
	var law := law_of(ruler)
	if law == null or follower == Emblem.Id.NONE:
		return {}
	match Emblem.distance(follower, ruler):
		0:
			return law.modifiers
		1:
			return _scaled(law.modifiers, NEIGHBOUR_SHARE)
		Emblem.OPPOSITE_DISTANCE:
			return OPPOSITE_MODIFIERS
	return {}


static func _scaled(modifiers: Dictionary[Stat.Id, float], factor: float) -> Dictionary[Stat.Id, float]:
	var result: Dictionary[Stat.Id, float] = {}
	for stat in modifiers:
		result[stat] = modifiers[stat] * factor
	return result
