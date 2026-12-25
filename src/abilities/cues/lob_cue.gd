class_name LobCue
extends AbilityCue
## Throws something in a high arc at where the target stands right now.

@export var lob: LobDefinition
## Where it leaves the hand: metres up and ahead.
@export var height := 1.6
@export var ahead := 0.3
## How far it goes without a target, and at most.
@export var farthest := 11.0
## How far beside the target it may come down, in metres.
@export var scatter := 0.4


func fire(use: AbilityUse) -> void:
	var from := use.user.position + use.aim * ahead + Vector3.UP * height
	var way := use.aim_point(farthest) - use.user.position
	way.y = 0.0 # the target may be in the middle of a jump
	var missed := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf() * scatter
	use.battle.lob(use.user, lob, from, use.user.position + way.limit_length(farthest) + missed)
