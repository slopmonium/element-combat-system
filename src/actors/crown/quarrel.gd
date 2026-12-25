class_name Quarrel
extends RefCounted
## What heirs do about the crown while they have nobody against them: every now and then one of them
## goes for whoever wears it, who loses it, and it is up to all of them who gets it next.

## The sign with which a blow at the wearer lands.
const CHALLENGE := &"challenge"
## Seconds between one and the next.
const PAUSE := Vector2(5.0, 11.0)
## How near they have to stand, in metres.
const REACH := 5.0

var _heirs: Heirs
var _left := randf_range(1.5, PAUSE.x)


func _init(heirs: Heirs) -> void:
	_heirs = heirs


## Whether nobody disturbs them.
func is_on() -> bool:
	return not _heirs.living.is_empty() and _heirs.living.all(func(heir: Actor) -> bool: return heir.combatant.calm)


## Call this while [param wearer] has the crown on.
func advance(wearer: Actor, delta: float) -> void:
	if not is_on():
		return
	_left -= delta
	if _left > 0.0:
		return
	var rivals := _heirs.able(wearer).filter(func(heir: Actor) -> bool: return _can_go_for(heir, wearer))
	if rivals.is_empty():
		return
	_left = randf_range(PAUSE.x, PAUSE.y)
	var rival: Actor = rivals.pick_random()
	rival.use(Heirs.claim_of(rival).challenge, wearer.global_position - rival.global_position)


func _can_go_for(heir: Actor, wearer: Actor) -> bool:
	return heir.can_use(Heirs.claim_of(heir).challenge) and CombatantRegistry.flat_distance(heir.global_position, wearer.global_position) < REACH
