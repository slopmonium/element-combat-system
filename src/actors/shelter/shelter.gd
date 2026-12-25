class_name Shelter
extends Node
## Protects the companions of an enemy who stand near it. It fails while that enemy reels or has lost
## its temper, and it is not needed in peace. Whoever shelters others gets no shelter, or two of them would never fall.

signal raised
signal lowered
signal covered(companion: Combatant)
signal uncovered(companion: Combatant)

const INTERVAL := 0.2
const NOBODY: Array[Combatant] = []

@export var actor: Actor

var definition: ShelterDefinition

var _battle: Battle
var _until_look := 0.0
var _is_up := false
var _covered: Array[Combatant] = []


## The one that belongs to [param body], or null.
static func of(body: Node) -> Shelter:
	for child in body.get_children():
		if child is Shelter:
			return child
	return null


func setup(battle: Battle, shelter: ShelterDefinition) -> void:
	_battle = battle
	definition = shelter
	battle.combatant_left.connect(func(who: Combatant) -> void: _cover(_covered.filter(func(other: Combatant) -> bool: return other != who)))
	set_physics_process(shelter != null)


func _ready() -> void:
	set_physics_process(false)


func _exit_tree() -> void:
	_cover(NOBODY)


func _physics_process(delta: float) -> void:
	_until_look -= delta
	if _until_look > 0.0:
		return
	_until_look = INTERVAL
	var companions := _companions() if _holds() else NOBODY
	_raise(not companions.is_empty())
	_cover(companions.filter(_is_near))


func _holds() -> bool:
	var broken := definition.broken_by != null and actor.combatant.statuses.has(definition.broken_by.id)
	return not broken and not actor.is_helpless() and not actor.combatant.calm


## Those of its side who could be sheltered, wherever they are.
func _companions() -> Array[Combatant]:
	return _battle.registry.companions_of(actor.combatant).filter(func(other: Combatant) -> bool:
		var shelter := of(other.body)
		return other.allegiance() == actor.combatant.allegiance() and (shelter == null or shelter.definition == null))


func _is_near(companion: Combatant) -> bool:
	return CombatantRegistry.flat_distance(companion.position, actor.global_position) <= definition.reach


func _raise(up: bool) -> void:
	if up == _is_up:
		return
	_is_up = up
	if up:
		raised.emit()
	else:
		lowered.emit()


## Two shelters may cover the same companion. If one lets go, the other gives it back.
func _cover(companions: Array[Combatant]) -> void:
	for before in _covered.duplicate():
		if not before in companions:
			_covered.erase(before)
			before.statuses.remove(definition.status.id)
			uncovered.emit(before)
	for companion in companions:
		if not companion.statuses.has(definition.status.id):
			companion.statuses.apply(definition.status, actor.combatant)
		if not companion in _covered:
			_covered.append(companion)
			covered.emit(companion)
