class_name CrownSounds
extends Node
## Lets one hear where the crown of the Heirs goes, and the order to strike.

@export var succession: Succession
@export var world: WorldSounds
@export var falling: SoundCue
@export var taken: SoundCue
@export var worn: SoundCue
@export var stolen: SoundCue
@export var summons: SoundCue


func _ready() -> void:
	succession.crown_made.connect(func(crown: Crown) -> void: crown.moved.connect(func(to: Crown.Spot) -> void: _ring(crown, to)))
	succession.summoned.connect(func(wearer: Actor, _others: Array[Actor]) -> void: world.play(summons, wearer.combatant.heart))


func _ring(crown: Crown, to: Crown.Spot) -> void:
	match to:
		Crown.Spot.ROLLING:
			world.play(falling, crown.goal)
		Crown.Spot.CARRIED:
			world.play(taken, crown.goal)
		Crown.Spot.WORN:
			world.play(worn, crown.bearer.heart)
		Crown.Spot.STOLEN:
			world.play(stolen, crown.bearer.heart)
