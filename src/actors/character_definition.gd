class_name CharacterDefinition
extends ActorDefinition
## A playable character and its kit.

@export var title: String = ""
@export_multiline var summary: String = ""
@export_group("Kit")
@export var combo: Array[AbilityDefinition] = []
@export var charged: AbilityDefinition
@export var skill: AbilityDefinition
@export var ultimate: AbilityDefinition
@export var dodge: AbilityDefinition
@export var parry: AbilityDefinition


func full_name() -> String:
	return "%s, %s" % [display_name, title] if title else display_name
