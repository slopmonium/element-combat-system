class_name CommonsSounds
extends Node
## Lets those things in the Commons be heard that answer to blows.

@export var world: WorldSounds

@export_group("Cues")
@export var drum: SoundCue
@export var crack: SoundCue
@export var crash: SoundCue


func listen_to(strikable: Strikable) -> void:
	var cue := drum if strikable.stuff == Strikable.Stuff.DRUM else crack
	strikable.struck.connect(func(_hit: HitDefinition) -> void: world.play(cue, strikable.global_position))
	if strikable is Breakable:
		(strikable as Breakable).broke.connect(func() -> void: world.play(crash, strikable.global_position))


## Everything that may be heard.
func all_streams() -> Array[AudioStream]:
	return drum.variations + crack.variations + crash.variations
