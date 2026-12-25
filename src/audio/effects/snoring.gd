class_name Snoring
extends RefCounted
## Lets every breath of a sleeping creature be heard.

var _creature: Actor
var _voice: CreatureVoice
var _until := 0.0


func _init(creature: Actor, voice: CreatureVoice) -> void:
	_creature = creature
	_voice = voice


func is_over() -> bool:
	return not is_instance_valid(_creature) or not _creature.combatant.is_alive()


func play_on(world: WorldSounds, delta: float) -> void:
	if is_over() or not _creature.combatant.asleep or _creature.abilities.is_busy():
		_until = 0.0
		return
	_until -= delta
	if _until <= 0.0:
		_until = _voice.breath
		world.play(_voice.snore, _creature.combatant.heart)
