class_name Onslaught
extends Node3D
## Runs one strike that goes on for a while. It stands where the attacker stands and looks where it
## strikes right now. Its looks are added by whoever listens to Battle.

signal struck(victim: Combatant)
signal ended

var definition: OnslaughtDefinition
var attacker: Combatant

var _battle: Battle
var _aim: Vector3
var _age := 0.0
var _until_strike := 0.0
var _struck: Array[Combatant] = []


func begin(battle: Battle, combatant: Combatant, onslaught: OnslaughtDefinition, aim: Vector3) -> void:
	_battle = battle
	attacker = combatant
	definition = onslaught
	_aim = aim


## Where it strikes right now.
func forward() -> Vector3:
	return _aim.rotated(Vector3.UP, deg_to_rad(definition.turn_at(_age / definition.duration)))


func battle() -> Battle:
	return _battle


## Ends it, early or on time.
func stop() -> void:
	if is_queued_for_deletion():
		return
	set_physics_process(false)
	ended.emit()
	queue_free()


func _ready() -> void:
	_follow()
	var element := _element()
	if element:
		element.begin(self)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(attacker) or not attacker.is_alive():
		stop()
		return
	_age += delta
	_follow()
	_until_strike -= delta
	if _until_strike <= 0.0:
		_until_strike += definition.interval
		_strike()
	if _age >= definition.duration:
		stop()


func _follow() -> void:
	global_position = attacker.position
	global_basis = Basis.looking_at(forward())


func _strike() -> void:
	var element := _element()
	for victim in _battle.registry.hostile_to(attacker):
		if definition.once_each and _struck.has(victim):
			continue
		if not definition.hit.contains(global_position, forward(), victim.position, victim.radius):
			continue
		if _battle.hits.land(attacker, victim, definition.hit, global_position):
			_struck.append(victim)
			struck.emit(victim)
			if element:
				element.touch(self, victim)
	if element:
		element.sweep_over(self)


func _element() -> ElementalEffect:
	return definition.elements.get(attacker.emblem)
