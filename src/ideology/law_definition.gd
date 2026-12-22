class_name LawDefinition
extends Resource
## What followers gain while an emblem rules.

@export var emblem: Emblem.Id = Emblem.Id.NONE
@export var display_name: String = ""
@export_multiline var description: String = ""
## Added to a full follower's stats.
@export var modifiers: Dictionary[Stat.Id, float] = {}
