class_name ShootCue
extends AbilityCue
## Fires one or more shots in a fan.

@export var projectile: ProjectileDefinition
@export var count := 1
## Angle between neighbouring shots in degrees.
@export var spread := 12.0
@export var height := 1.2


func fire(use: AbilityUse) -> void:
	var from := use.user.position + Vector3.UP * height + use.aim * 0.6
	for index in count:
		var angle := deg_to_rad(spread) * (index - (count - 1) / 2.0)
		var direction := use.aim.rotated(Vector3.UP, angle)
		use.battle.shoot(use.user, projectile, from, direction, use.target)
