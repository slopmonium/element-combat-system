class_name Heirs
extends RefCounted
## Those who fight over one crown, as long as they live. Each one that falls makes the others stronger.

signal shaken(heir: Actor)
signal fell(heir: Actor)

var living: Array[Actor] = []

var _inheritance: Array[StatusDefinition]
var _fallen := 0


func _init(inheritance: Array[StatusDefinition]) -> void:
	_inheritance = inheritance


func add(heir: Actor) -> void:
	living.append(heir)
	_strengthen(heir)
	heir.staggered.connect(shaken.emit.bind(heir))
	heir.fell.connect(_on_fell.bind(heir))


## Forgets one that is taken away.
func dismiss(who: Combatant) -> void:
	living.erase(who.body)


## Those who could do something right now, without [param other].
func able(other: Actor = null) -> Array[Actor]:
	return living.filter(func(heir: Actor) -> bool: return heir != other and not heir.is_helpless() and heir.combatant.allegiance() == heir.combatant.faction)


## The nearest of those who could do something, or null.
func nearest_to(at: Vector3) -> Actor:
	var best: Actor = null
	for heir in able():
		if best == null or heir.global_position.distance_squared_to(at) < best.global_position.distance_squared_to(at):
			best = heir
	return best


static func claim_of(heir: Actor) -> ClaimDefinition:
	return (heir.definition as EnemyDefinition).claim


func _on_fell(heir: Actor) -> void:
	living.erase(heir)
	_fallen += 1
	for other in living:
		_strengthen(other)
	fell.emit(heir)


func _strengthen(heir: Actor) -> void:
	if _fallen == 0 or _inheritance.is_empty():
		return
	var last := mini(_fallen, _inheritance.size()) - 1
	if last > 0:
		heir.combatant.statuses.remove(_inheritance[last - 1].id)
	heir.combatant.statuses.apply(_inheritance[last], heir.combatant)
