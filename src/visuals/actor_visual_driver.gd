class_name ActorVisualDriver
extends Node
## Watches an actor and tells its visual what to show. Neither knows the other.

const HIT_FLASH := Color(1.0, 1.0, 1.0, 0.75)

@export var actor: Actor
@export var fallback_visual: PackedScene

var visual: ActorVisual


func _ready() -> void:
	actor.prepared.connect(_on_prepared)


func _on_prepared() -> void:
	var scene := actor.definition.visual if actor.definition.visual else fallback_visual
	visual = scene.instantiate()
	actor.add_child(visual)
	visual.configure(actor.definition, EmblemCatalog.color_of(actor.combatant.emblem))
	actor.abilities.started.connect(_on_ability_started)
	actor.abilities.finished.connect(func(_ability: AbilityDefinition) -> void: visual.stop_action())
	actor.abilities.interrupted.connect(func(_ability: AbilityDefinition) -> void: visual.stop_action())
	actor.combatant.hit_taken.connect(func(_report: HitReport) -> void: visual.flash(HIT_FLASH, 0.09))
	actor.fell.connect(func() -> void: visual.play_defeat())


func _process(_delta: float) -> void:
	if visual == null or not actor.combatant.on_field:
		return
	visual.set_action_speed(actor.combatant.stats.value(Stat.Id.ATTACK_SPEED))
	visual.set_motion(
		actor.motor.walk_speed() / actor.definition.move_speed, not actor.motor.is_grounded()
	)
	visual.set_helpless(actor.is_helpless() and actor.combatant.is_alive())


func _on_ability_started(use: AbilityUse) -> void:
	var ability := use.ability
	var contact := ability.duration * 0.5
	if not ability.cues.is_empty():
		contact = INF
		for cue in ability.cues:
			contact = minf(contact, cue.time)
	visual.play_action(ability.animation, ability.duration, contact)
