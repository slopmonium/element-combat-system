class_name OverreachCue
extends AbilityCue
## Whoever has struck nobody with the ability until now comes to grief, and is helpless for a while.

@export var helpless_for := 3.0


func fire(use: AbilityUse) -> void:
	if not use.landed:
		use.user.overreached.emit(helpless_for)
