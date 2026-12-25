class_name PackSounds
extends Node
## Lets a pack be heard: snarls as it falls upon somebody, bites, and a far howl as it leaves.

@export var battle: Battle
@export var world: WorldSounds

@export_group("Cues")
@export var bite: SoundCue
@export var pounce: SoundCue
@export var farewell: SoundCue


func _ready() -> void:
	battle.pack_called.connect(_on_pack_called)


func _on_pack_called(pack: HuntingPack) -> void:
	pack.bitten.connect(func(at: Vector3) -> void: world.play(bite, at))
	pack.pounced.connect(func() -> void: world.play(pounce, pack.leader_at + Vector3.UP))
	pack.leaving.connect(func() -> void: world.play(farewell, pack.leader_at + Vector3.UP))
