class_name NearHider
extends Node
## Hides fighters who stand so close to the camera that they would block the view.

const CLEARANCE := 2.1

@export var battle: Battle
@export var lens: Camera3D


func _process(_delta: float) -> void:
	for combatant in battle.registry.all():
		var actor := combatant.body as Actor
		if not combatant.on_field:
			continue
		var chest := actor.global_position + Vector3.UP * actor.definition.height * 0.6
		var reach := CLEARANCE + actor.definition.radius
		actor.visible = lens.global_position.distance_to(chest) > reach
