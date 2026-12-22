class_name EnemyDefinition
extends ActorDefinition
## An enemy archetype. Any emblem can be given to it when it is spawned.

@export var attacks: Array[EnemyAttack] = []
@export var rally: AbilityDefinition
@export_group("Behaviour")
## Distance it tries to keep while waiting for its turn.
@export var preferred_distance := 4.0
@export var rest_minimum := 1.0
@export var rest_maximum := 2.2
## Chance to rally instead of attacking, when its emblem does not rule.
@export_range(0.0, 1.0) var rally_chance := 0.2
