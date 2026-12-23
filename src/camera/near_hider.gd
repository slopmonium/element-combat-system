class_name NearHider
extends Node
## Hides fighters who block the view: those too close to the lens, and where a scene asks for
## it also those between the lens and the one it is about, who always shows.

const CLEARANCE := 2.1
## How close to the line of sight others may stand.
const ELBOW_ROOM := 0.25

@export var battle: Battle
@export var lens: Camera3D
@export var scenes: SceneCamera


func _process(_delta: float) -> void:
	var star := scenes.subject as Actor
	for combatant in battle.registry.all():
		var actor := combatant.body as Actor
		if not combatant.on_field:
			continue
		actor.visible = actor == star or not (_is_near(actor) or (star and scenes.is_alone and _is_between(actor, star)))


func _is_near(actor: Actor) -> bool:
	return lens.global_position.distance_to(_chest(actor)) <= CLEARANCE + actor.definition.radius


func _is_between(actor: Actor, star: Actor) -> bool:
	var chest := _chest(actor)
	var closest := Geometry3D.get_closest_point_to_segment(chest, lens.global_position, _chest(star))
	return closest.distance_to(chest) < actor.definition.radius + ELBOW_ROOM and not closest.is_equal_approx(_chest(star))


static func _chest(actor: Actor) -> Vector3:
	return actor.global_position + Vector3.UP * actor.definition.height * 0.6
