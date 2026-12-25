class_name Inhabitant
extends RefCounted
## Someone who lives in a place, and where.

## It was defeated.
@warning_ignore("unused_signal")
signal fell

var definition: EnemyDefinition
var emblem: Emblem.Id
var at: Vector3
## What they look at while nothing happens. INF for nothing.
var toward := Vector3.INF
## Set while it is there.
var brain: EnemyBrain


func _init(who: EnemyDefinition, believes: Emblem.Id, where: Vector3) -> void:
	definition = who
	emblem = believes
	at = where
