class_name BurstPerformance
extends RefCounted
## One staging of an ultimate: who performs it, where its blow lands, and how far it is. Its
## time follows the ability's, so a freeze or slow motion holds everything together.

## The ability moves on in steps, so this may be off by as much as a slow one.
const LEEWAY := 0.035

var seconds := 0.0
var actor: Actor
## The middle of the area the blow covers, on the ground, and its size.
var centre := Vector3.ZERO
var reach := 5.0
## When the blow lands, or the last one if there are several.
var strike := 1.0
## Where the performer stood at the beginning, turned the way the blow goes. +X is right.
var ground := Transform3D.IDENTITY

var _use: AbilityUse


func _init(use: AbilityUse) -> void:
	_use = use
	actor = use.user.body as Actor
	var feet := Ground.under(actor, actor.global_position)
	ground = Transform3D(Basis.looking_at(use.aim), feet)
	for cue in use.ability.cues:
		if cue is StrikeCue:
			var hit := (cue as StrikeCue).hit
			strike = cue.time
			reach = hit.reach
			centre = Ground.under(actor, feet + use.aim * (use.ability.lunged_by(cue.time) + hit.forward_offset), 4.0, 12.0)


## Whether the ability still goes on.
func is_live() -> bool:
	return is_instance_valid(actor) and actor.abilities.current == _use


func has_struck() -> bool:
	return seconds >= strike


func advance(delta: float) -> void:
	if not is_live():
		seconds += delta
		return
	var elapsed := actor.abilities.elapsed
	var next := seconds + delta * actor.combatant.stats.value(Stat.Id.ATTACK_SPEED)
	seconds = maxf(seconds, clampf(next, elapsed - LEEWAY, elapsed + LEEWAY))


## Where a joint of the performer is in the world.
func joint(title: StringName) -> Transform3D:
	var visual := ActorVisual.of(actor) if is_instance_valid(actor) else null
	return visual.joint(title) if visual else ground.translated_local(Vector3.UP)


## Every blow of the ability, in order. The last one is what the scene is about.
func blows() -> Array[StrikeCue]:
	var result: Array[StrikeCue] = []
	result.assign(_use.ability.cues.filter(func(cue: AbilityCue) -> bool: return cue is StrikeCue))
	return result


## The foes in the area right now.
func foes() -> Array[Combatant]:
	return _use.battle.registry.hostile_to(_use.user, centre, reach) if is_instance_valid(actor) else [] as Array[Combatant]
