class_name LawEnforcer
extends RefCounted
## Keeps every combatant's stats in line with the ruling law.

const SOURCE := &"law"

var _compass: Compass
var _laws: LawBook
var _registry: CombatantRegistry


func _init(compass: Compass, laws: LawBook, registry: CombatantRegistry) -> void:
	_compass = compass
	_laws = laws
	_registry = registry
	_compass.regime_changed.connect(func(_change: RegimeChange) -> void: enforce_on_all())
	_compass.regime_fell.connect(func(_previous: Emblem.Id) -> void: enforce_on_all())


func enforce_on_all() -> void:
	for combatant in _registry.all():
		enforce_on(combatant)


func enforce_on(combatant: Combatant) -> void:
	combatant.stats.set_source(SOURCE, _laws.modifiers_for(combatant.emblem, _compass.ruler))
