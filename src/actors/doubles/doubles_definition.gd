class_name DoublesDefinition
extends Resource
## How an enemy hides among false copies of itself.

@export var count := 2
## How far from its foe they all stand, in metres, and how many degrees apart.
@export var distance := 5.5
@export var spread := 42.0
## Seconds until the false ones go by themselves.
@export var lasting := 14.0
## Seconds until the first of them attacks, and between one and the next. Who goes first is up to chance.
@export var first_attack := 0.5
@export var one_after_another := 0.5
## How hard the false ones strike, as a share of what the true one does.
@export_range(0.0, 1.0) var share_of_power := 0.4
## For whoever strikes a false one.
@export var deceived: StatusDefinition


## What a false [param truth] is: it looks the same and attacks the same, but cannot do what this is
## given for ([param dividing]) nor stir up anything else.
func falsehood_of(truth: EnemyDefinition, dividing: AbilityDefinition) -> EnemyDefinition:
	var falsehood: EnemyDefinition = truth.duplicate()
	falsehood.hollow = true
	falsehood.throws_shadow = false
	falsehood.doubles = null
	falsehood.rally = null
	falsehood.reflexes = []
	falsehood.attacks = truth.attacks.filter(func(attack: EnemyAttack) -> bool: return attack.ability != dividing)
	falsehood.power = truth.power * share_of_power
	return falsehood
