class_name ReactionVfx
extends Node
## Gives each reaction family its own look, in the colours of the two ideas.

@export var battle: Battle
@export var effects: EffectFactory


func _ready() -> void:
	battle.reactions.reacted.connect(_on_reacted)


func _on_reacted(report: ReactionReport) -> void:
	var first := EmblemCatalog.color_of(report.earlier)
	var second := EmblemCatalog.color_of(report.trigger)
	var chest := report.position + Vector3.UP * 1.1
	effects.sigil(chest + Vector3.UP * 0.5, report.earlier, 0.75, 0.8, -1.9)
	effects.sigil(chest + Vector3.UP * 0.5, report.trigger, 0.75, 0.8, 1.9)
	match report.definition.family():
		ReactionDefinition.Family.ACCORD:
			effects.ring(report.position, 3.6, first, 0.6)
			effects.ring(report.position, 2.6, second, 0.75)
			effects.star(chest, 1.8, first.lerp(second, 0.5), 0.4)
		ReactionDefinition.Family.TENSION:
			effects.ring(report.position, 2.6, second, 0.7, 0.5)
			effects.star(chest, 2.0, first, 0.5)
			effects.star(chest, 1.5, second, 0.6, PI / 4.0)
			effects.shards(chest, 2.4, second, 0.5)
		ReactionDefinition.Family.SCHISM:
			effects.pillar(report.position, 1.3, first, second, 0.9)
			effects.ring(report.position, 5.2, first, 0.6)
			effects.ring(report.position, 4.0, second, 0.85)
			effects.star(chest, 3.6, Color.WHITE, 0.4)
			effects.shards(chest, 4.0, first, 0.7)
			effects.shards(chest, 3.2, second, 0.6)
