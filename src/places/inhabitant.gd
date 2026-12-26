class_name Inhabitant
extends RefCounted
## Someone who lives in a place, and where.

## It was defeated.
@warning_ignore("unused_signal")
signal fell

var definition: EnemyDefinition
var emblem: Emblem.Id
var at: Vector3:
	get: return berth.global_position if berth else at
## A place that moves on, in which they live. Null for whoever lives in one spot.
var berth: Node3D
## The middle of where they live with others. Their own spot if there are none.
var middle: Vector3
## What they look at while nothing happens. INF for nothing.
var toward := Vector3.INF
## What they mind together with others, and the line they fight in. Null for neither.
var watch: Watch
var line: Formation
## Whether that line follows them.
var leads := false
## Those who all look alike, if they are one of them.
var masquerade: Masquerade
## Those who are tied to each other, and whether this one holds the threads.
var kin: Kinship
var keeps_kin := false
## Whether it fights whoever lives there and holds the opposite emblem.
var feuds := false
## Set while it is there.
var brain: EnemyBrain


func _init(who: EnemyDefinition, believes: Emblem.Id, where: Vector3) -> void:
	definition = who
	emblem = believes
	at = where
	middle = where
