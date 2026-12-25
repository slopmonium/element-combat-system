class_name DownfallVfx
extends Node
## Dust and scraps where somebody who flies is brought down. It only listens.

## Seconds that it takes from the air to the ground.
const DROP := 0.13
const DUST_REACH := 0.9
const SCRAPS := 1.7

@export var battle: Battle
@export var effects: EffectFactory


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor and combatant.fallen_height > 0.0:
		actor.staggered.connect(func() -> void: get_tree().create_timer(DROP).timeout.connect(_burst.bind(combatant)))


func _burst(combatant: Combatant) -> void:
	if not is_instance_valid(combatant) or not combatant.on_field:
		return
	effects.add_child(GroundBurst.of_fall(Ground.under(effects, combatant.position), DUST_REACH))
	effects.shards(combatant.heart, SCRAPS, EmblemCatalog.color_of(combatant.emblem), 0.55)
