class_name StanceCue
extends AbilityCue
## Puts a status on the user that ends with the ability at the latest, also if that is interrupted.

@export var status: StatusDefinition


func fire(use: AbilityUse) -> void:
	use.user.statuses.apply(status, use.user)
	use.ended.connect(func() -> void: use.user.statuses.remove(status.id), CONNECT_ONE_SHOT)
