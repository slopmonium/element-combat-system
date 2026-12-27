class_name ListeningDuty
extends Duty
## Goes for the last noise a foe made, whether they are still there or not. Where nobody is to be
## found it stands and listens.

const THERE := 1.2
## Seconds for which a noise is worth a blow.
const FRESH := 0.6

var _habit: ListeningHabit
var _noise := Vector3.INF
var _age := 0.0
var _rest := 0.6


func _init(habit: ListeningHabit) -> void:
	_habit = habit


func fulfil(actor: Actor, foe: Combatant) -> bool:
	var delta := actor.get_physics_process_delta_time()
	_rest -= delta * actor.combatant.stats.value(Stat.Id.COOLDOWN_RATE)
	_age += delta
	if _hears(actor, foe):
		_noise = foe.position
		_age = 0.0
	if not _noise.is_finite():
		actor.walk(Vector3.ZERO)
		return true
	var way := flat(_noise - actor.global_position)
	var attack := _attack_at(way.length())
	if attack and _rest <= 0.0 and actor.can_use(attack):
		_rest = _habit.rest
		actor.use(attack, way if way.length() > 0.1 else actor.motor.heading)
		if attack == _habit.charge:
			_noise = Vector3.INF # it finds out there
		return true
	_walk_up_to(way, actor)
	return true


func _hears(actor: Actor, foe: Combatant) -> bool:
	return CombatantRegistry.flat_distance(foe.position, actor.global_position) <= Loudness.of(foe.body as Actor) + actor.combatant.radius


func _attack_at(distance: float) -> AbilityDefinition:
	if distance <= _habit.lash_within:
		return _habit.lash if _age < FRESH else null
	return _habit.charge if distance >= _habit.charge_from and distance <= _habit.charge_until else null


func _walk_up_to(way: Vector3, actor: Actor) -> void:
	actor.motor.face(way)
	if way.length() < THERE:
		_noise = Vector3.INF
		way = Vector3.ZERO
	actor.walk(way.normalized() if way else Vector3.ZERO, _habit.pace)
