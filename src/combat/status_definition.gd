class_name StatusDefinition
extends Resource
## A timed condition: stat changes, lost control, damage over time.

enum Affliction {
	STUNNED = 1, ## Cannot act or move.
	LEASHED = 2, ## Cannot dodge.
	TAMED = 4, ## Fights for the other side.
}

@export var id: StringName
@export var display_name: String = ""
@export var beneficial := false
@export var duration := 5.0
@export var modifiers: Dictionary[Stat.Id, float] = {}
@export_flags("Stunned", "Leashed", "Tamed") var afflictions := 0
@export var breaks_on_hit := false
@export_group("Damage over time")
@export var tick_interval := 0.0
## Share of the source's power dealt each tick.
@export var tick_damage := 0.0
