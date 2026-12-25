class_name DoublesSounds
extends Node
## Lets one hear how an enemy and its false copies take their places, and how those go.

@export var battle: Battle
@export var world: WorldSounds
@export var smoke: SoundCue


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var doubles := Doubles.of(combatant.body)
	if doubles:
		doubles.appeared.connect(_puff)
		doubles.vanished.connect(_puff)


func _puff(at: Vector3) -> void:
	world.play(smoke, at + Vector3.UP)
