class_name FrontGuard
extends Node
## Keeps a [Ward] up in front of an enemy that holds its [OuterShell] there, wherever it turns. It comes
## down while the enemy is helpless, and for good when the shell breaks.

@export var actor: Actor


func _ready() -> void:
	set_physics_process(false)


func setup(definition: ShellDefinition) -> void:
	set_physics_process(definition != null and definition.guards_front)


func _physics_process(_delta: float) -> void:
	var fighter := actor.combatant
	var is_over := fighter.shell == null or fighter.shell.is_broken()
	if is_over or actor.is_helpless():
		fighter.ward.lower()
		set_physics_process(not is_over)
	else:
		fighter.ward.raise(-actor.global_basis.z)
