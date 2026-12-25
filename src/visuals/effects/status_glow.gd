class_name StatusGlow
extends Node
## Lets the emblem's colour on a body shine while a status holds that everybody should see from afar.

## How strongly, by the status's id. Statuses that are not listed do not show like this.
const STRENGTHS: Dictionary[StringName, float] = {&"fury": 1.0, &"wrath": 1.0, &"crowned": 0.7, &"robbed": 1.0, &"stolen_crown": 0.35}
const SECONDS := 0.45

@export var battle: Battle


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	combatant.statuses.applied.connect(func(status: StatusDefinition) -> void:
		_fade(combatant, 0.0, STRENGTHS.get(status.id, 0.0)))
	combatant.statuses.removed.connect(func(status: StatusDefinition) -> void:
		_fade(combatant, STRENGTHS.get(status.id, 0.0), 0.0))


func _fade(combatant: Combatant, from: float, to: float) -> void:
	var visual := ActorVisual.of(combatant.body)
	if visual and from != to:
		visual.create_tween().tween_method(visual.shine, from, to, SECONDS)
