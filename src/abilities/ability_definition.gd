class_name AbilityDefinition
extends Resource
## A timed action: an animation, some movement, and cues that fire along the way.
## Times are in seconds at normal attack speed.

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var animation: StringName
## Shows its name and progress above the user, for actions worth interrupting.
@export var announced := false
@export var duration := 0.5
## From here on, the next action may cut this one short.
@export var cancel_time := 0.35
@export var cues: Array[AbilityCue] = []
@export_group("Cost")
@export var cooldown := 0.0
@export var energy_cost := 0.0
@export_group("Movement")
@export var lunge_distance := 0.0
@export var lunge_start := 0.0
@export var lunge_end := 0.15
## Stop lunging in front of the target instead of passing through.
@export var lunge_stops_at_target := true
## Metres that it leaves between itself and the target then. Whoever has a long neck needs more.
@export var lunge_gap := 0.5
## Runs through others while it lunges, instead of bumping into them.
@export var barges := false
## Seconds that it is dazed if it lunges into a wall. 0 does nothing.
@export var crash_stagger := 0.0
## Keeps turning toward the target until this time.
@export var track_until := 0.1
@export_group("Defence")
@export var invulnerable_from := 0.0
@export var invulnerable_until := 0.0
## Cannot be knocked out of it.
@export var steadfast := false
@export_group("Parry")
## While inside this window, swapping characters parries the attack.
@export var parry_from := 0.0
@export var parry_until := 0.0


func can_be_parried() -> bool:
	return parry_until > parry_from
