class_name ClaimDefinition
extends Resource
## What an enemy does as one of several who fight over a crown.

@export var crown: CrownDefinition
## How it picks the crown up and puts it on. Its signs are [constant Succession.GRASPED] and [constant Succession.DONNED].
@export var taking: AbilityDefinition
## How it tells the others to strike, while it wears the crown. Its sign is [constant RoyalOrders.STRIKE].
@export var order: AbilityDefinition
## How it strikes when another tells it to.
@export var joint_strike: AbilityDefinition
## How it goes for whoever wears the crown while nobody disturbs them. It hurts nobody. Its sign is [constant Quarrel.CHALLENGE].
@export var challenge: AbilityDefinition
@export_group("Looks")
## What it carries the crown with until it wears it: a joint, and where the middle of the crown is, seen from that.
@export var held_by: StringName = &"hand_l"
@export var held_at := Vector3(0.15, 0.0, 0.04)
## Holds it upright by its rim. Otherwise it hangs on the joint, as on a blade, and leans with it.
@export var held_upright := true


func abilities() -> Array[AbilityDefinition]:
	return [taking, order, joint_strike, challenge]
