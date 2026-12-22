class_name HitDefinition
extends Resource
## One strike: how hard, how far, and whether it carries the attacker's emblem.

## Multiple of the attacker's power.
@export var damage := 1.0
## Whether it leaves the attacker's ideology mark.
@export var marks := false
@export var poise_damage := 10.0
@export var energy := 3.0
@export var heavy := false
@export_group("Shape")
@export var reach := 2.4
## Full width of the arc in degrees. 360 is a circle.
@export_range(1.0, 360.0) var arc := 120.0
## How far in front of the attacker the shape is centred.
@export var forward_offset := 0.0
@export_group("Push")
@export var knockback := 2.0
@export var lift := 0.0

const HEIGHT := 3.0


func contains(origin: Vector3, forward: Vector3, target: Vector3, target_radius: float) -> bool:
	if absf(target.y - origin.y) > HEIGHT:
		return false
	var offset := target - (origin + forward * forward_offset)
	offset.y = 0.0
	var distance := offset.length()
	if distance - target_radius > reach:
		return false
	if arc >= 360.0 or distance <= target_radius + 0.3:
		return true
	return rad_to_deg(forward.angle_to(offset)) <= arc / 2.0
