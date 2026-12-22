class_name Inhabitant
extends RefCounted
## Someone a place starts out with, and where.

var definition: EnemyDefinition
var emblem: Emblem.Id
var at: Vector3
## Set once it has settled there.
var brain: EnemyBrain


func _init(who: EnemyDefinition, believes: Emblem.Id, where: Vector3) -> void:
	definition = who
	emblem = believes
	at = where
