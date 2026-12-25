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
## Whether it strikes the ground so hard that dust comes out of it, everywhere the blow reaches.
@export var shakes_ground := false
## Whether it is a scream, which no part of the body swings.
@export var is_scream := false
## Extra damage for a victim that is all but defeated, as a share. The less it is hurt, the less extra.
@export var savagery := 0.0
## A condition for whoever it hits, or null.
@export var inflicts: StatusDefinition
@export_group("Shape")
@export var reach := 2.4
## Full width of the arc in degrees. 360 is a circle.
@export_range(1.0, 360.0) var arc := 120.0
## How far in front of the attacker the shape is centred.
@export var forward_offset := 0.0
@export_group("Push")
@export var knockback := 2.0
@export var lift := 0.0
## Drags whoever it hits this share of the way to the attacker instead, as a whirlwind does.
@export_range(0.0, 1.0) var gathers := 0.0

const HEIGHT := 3.0
## Metres a second that take whoever is pushed one metre further, before the ground stops them.
const SPEED_FOR_A_METRE := 5.5


## Its damage to somebody who has [param health_left] of their health, from 0 to 1.
func damage_to(health_left: float) -> float:
	return damage * (1.0 + savagery * (1.0 - health_left))


## How whoever stands [param away] from the attacker is thrown, in metres a second.
func push_on(away: Vector3) -> Vector3:
	var flat := Vector3(away.x, 0.0, away.z)
	if gathers > 0.0:
		return -flat * gathers * SPEED_FOR_A_METRE + Vector3.UP * lift
	return flat.normalized() * knockback + Vector3.UP * lift


## The same blow by somebody who is this many times as large as usual, and reaches further.
func grown(factor: float) -> HitDefinition:
	if is_equal_approx(factor, 1.0):
		return self
	var larger: HitDefinition = duplicate()
	larger.reach *= factor
	larger.forward_offset *= factor
	return larger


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
