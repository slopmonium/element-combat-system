class_name RoyalOrders
extends RefCounted
## Lets whoever wears the crown tell the others to strike together. They take their places around
## their foe while it raises its weapon, and strike when it points. Whoever stops it stops them all.

signal summoned(wearer: Actor, others: Array[Actor])
signal unleashed(wearer: Actor)

const STRIKE := &"strike"
## From how far away it gives orders, in metres.
const EARSHOT := 13.0
## How many degrees away from it the others stand around their foe.
const APART := 105.0

var _battle: Battle
var _heirs: Heirs
var _crown: CrownDefinition
var _left: float


func _init(battle: Battle, heirs: Heirs, crown: CrownDefinition) -> void:
	_battle = battle
	_heirs = heirs
	_crown = crown
	_wait()


## Call this while [param wearer] has the crown on.
func advance(wearer: Actor, delta: float) -> void:
	_left -= delta
	if _left > 0.0 or wearer.combatant.calm or not wearer in _heirs.able() or wearer.abilities.is_busy():
		return
	var others := _heirs.able(wearer)
	var foe := _foe_of(wearer)
	if foe == null or others.is_empty() or others.any(func(other: Actor) -> bool: return other.abilities.is_busy()):
		return # whoever is in the middle of a blow would miss the sign
	_wait()
	_give(wearer, others, foe)


func _give(wearer: Actor, others: Array[Actor], foe: Combatant) -> void:
	wearer.use(Heirs.claim_of(wearer).order, foe.position - wearer.global_position, foe)
	wearer.abilities.current.ended.connect(_dismiss.bind(others), CONNECT_ONE_SHOT)
	var from := Duty.flat(wearer.global_position - foe.position).normalized()
	var turn := deg_to_rad(APART) * (1.0 if _is_right_of(others[0], from, foe) else -1.0)
	for other in others:
		EnemyBrain.of(other).duty = StandByDuty.new(from.rotated(Vector3.UP, turn), _crown.waiting_distance)
		turn = -turn
	summoned.emit(wearer, others)


## The wearer points at their foe.
func carry_out(wearer: Actor) -> void:
	unleashed.emit(wearer)
	for other in _heirs.able(wearer):
		var foe := _foe_of(other)
		var strike := Heirs.claim_of(other).joint_strike
		if foe and other.can_use(strike):
			other.use(strike, foe.position - other.global_position, foe)


func _dismiss(others: Array[Actor]) -> void:
	for other in others:
		if is_instance_valid(other) and EnemyBrain.of(other).duty is StandByDuty:
			EnemyBrain.of(other).duty = null


func _wait() -> void:
	_left = randf_range(_crown.order_minimum, _crown.order_maximum)


func _foe_of(heir: Actor) -> Combatant:
	var foes := _battle.registry.hostile_to(heir.combatant, heir.global_position, EARSHOT)
	return foes[0] if not foes.is_empty() else null


static func _is_right_of(other: Actor, from: Vector3, foe: Combatant) -> bool:
	return from.cross(other.global_position - foe.position).y > 0.0
