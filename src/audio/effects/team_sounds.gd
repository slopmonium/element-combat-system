class_name TeamSounds
extends Node
## Lets the team's changes be heard: swapping, and everyone striking in turn.

@export var team: Team
@export var chain_attack: ChainAttack
@export var plain: PlainSounds

@export_group("Cues")
@export var swap: SoundCue
@export var chain: SoundCue


func _ready() -> void:
	team.swapped.connect(func(_from: Actor, _to: Actor) -> void: plain.play(swap))
	chain_attack.began.connect(func() -> void: plain.play(chain))
