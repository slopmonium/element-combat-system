class_name QuakeVfx
extends Node
## Lets blows that shake the ground throw up dust all over what they strike. It only listens.

@export var battle: Battle
@export var effects: EffectFactory


func _ready() -> void:
	battle.attack_swung.connect(_on_attack_swung)


func _on_attack_swung(_attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> void:
	if hit.shakes_ground:
		var middle := origin + forward * hit.forward_offset
		effects.add_child(GroundBurst.new(Ground.under(effects, middle), hit.reach))
