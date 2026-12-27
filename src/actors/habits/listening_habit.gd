class_name ListeningHabit
extends Habit
## Fights without seeing anybody: it goes for the place where it heard something last. See [Loudness].

## How it rushes at a noise. It does not follow whoever leaves the place meanwhile.
@export var charge: AbilityDefinition
## The nearest and furthest noise worth a charge, in metres. It walks up to one further away.
@export var charge_from := 4.0
@export var charge_until := 13.0
## How it strikes around itself when something is heard close by.
@export var lash: AbilityDefinition
@export var lash_within := 3.4
## As a share of its speed.
@export var pace := 0.5
## Seconds between two attacks.
@export var rest := 1.4


func duty_from(_home: Vector3) -> Duty:
	return ListeningDuty.new(self)


func abilities() -> Array[AbilityDefinition]:
	return [charge, lash]
