class_name CrownVfx
extends Node
## Shows the crown of the Heirs, who has it, and how whoever wears it calls the others. It only listens.

signal _strands_ended

const EMBLEM := Emblem.Id.CROWN
const STAR := 1.6

@export var succession: Succession
@export var effects: EffectFactory

var _color := EmblemCatalog.color_of(EMBLEM)


func _ready() -> void:
	succession.crown_made.connect(_on_crown_made)
	succession.summoned.connect(_on_summoned)
	succession.unleashed.connect(_on_unleashed)


func _on_crown_made(crown: Crown) -> void:
	crown.add_child(CrownView.new(crown, EMBLEM))
	crown.moved.connect(func(to: Crown.Spot) -> void: _greet(crown, to))


func _greet(crown: Crown, to: Crown.Spot) -> void:
	match to:
		Crown.Spot.WORN:
			effects.star(_over(crown.bearer), STAR, _color, 0.4)
			effects.ring(crown.bearer.position, 3.0, _color, 0.7)
		Crown.Spot.STOLEN:
			effects.star(_over(crown.bearer), STAR * 1.5, _color, 0.5)
			effects.shards(_over(crown.bearer), STAR, _color, 0.6)
			effects.ring(crown.bearer.position, 5.0, _color, 0.7)
		Crown.Spot.ROLLING:
			effects.shards(crown.global_position + Vector3.UP, STAR, _color, 0.5)


## Strands of light go to all who are called, until they strike or the call is stopped.
func _on_summoned(wearer: Actor, others: Array[Actor]) -> void:
	var use := wearer.abilities.current
	effects.star(_over(wearer.combatant), STAR, _color, 0.5)
	for other in others:
		var thread := ShelterThread.new(func() -> Vector3: return _over(wearer.combatant), func() -> Vector3: return other.combatant.heart, _color)
		wearer.add_child(thread)
		use.ended.connect(thread.break_off)
		_strands_ended.connect(thread.break_off)
		other.tree_exiting.connect(thread.queue_free)


func _on_unleashed(wearer: Actor) -> void:
	_strands_ended.emit()
	effects.star(_over(wearer.combatant), STAR * 1.3, _color, 0.35, PI / 4.0)
	effects.ring(wearer.global_position, 6.0, _color, 0.6)


static func _over(who: Combatant) -> Vector3:
	return who.position + Vector3.UP * who.stature()
