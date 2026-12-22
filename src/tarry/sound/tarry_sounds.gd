class_name TarrySounds
extends Node
## Gives the lamp, the star and the other moving things of Tarry their sounds.

## The music should be silent, or may go on.
signal hushed(is_quiet: bool)

@export var world: WorldSounds
@export var plain: PlainSounds
@export var hum: StarHum

@export_group("Listens to")
@export var lamp: Lamp
@export var last_light: LastLight
@export var fall: StarFall
@export var door: BlueDoor
@export var lift: BasketLift
@export var room: StarRoom

@export_group("Cues")
@export var take: SoundCue
@export var hang: SoundCue
@export var go_out: SoundCue
@export var lurch: SoundCue
@export var doze: SoundCue
@export var open: SoundCue
@export var rope: SoundCue
@export var little_lamp: SoundCue


func _ready() -> void:
	lamp.taken.connect(func() -> void: world.play(take, lamp.global_position))
	lamp.hung.connect(_on_hung)
	lamp.went_out.connect(_on_lamp_out)
	fall.began.connect(func() -> void: plain.play(lurch))
	fall.ended.connect(hushed.emit.bind(false))
	last_light.star_slept.connect(func() -> void: plain.play(doze))
	last_light.said_good_night.connect(hushed.emit.bind(false))
	door.opened.connect(func() -> void: world.play(open, door.global_position))
	lift.set_off.connect(func(at: Vector3) -> void: world.play(rope, at))
	room.lamp_put_out.connect(func() -> void: world.play(little_lamp, room.global_position))


## Everything that may be heard.
func all_streams() -> Array[AudioStream]:
	var streams: Array[AudioStream] = [hum.stream]
	for cue: SoundCue in [take, hang, go_out, lurch, doze, open, rope, little_lamp]:
		streams.append_array(cue.variations)
	return streams


## It is back at its place after a fall, without anybody's hand: that makes no sound.
func _on_hung(hook: LampHook) -> void:
	if not fall.is_falling:
		world.play(hang, hook.global_position)


func _on_lamp_out(hook: LampHook) -> void:
	hushed.emit(true)
	world.play(go_out, hook.global_position)
