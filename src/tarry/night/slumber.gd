class_name Slumber
extends Node
## How deeply the star sleeps. Whatever shines because of it, or stopped because of it,
## changes along.

const MOONLIGHT := Color(0.60, 0.70, 1.0)
const DIMMEST := 0.55

@export var star: FallenStar
@export var starlight: Starlight
@export var air: StillAir
@export var atmosphere: Atmosphere
@export var drops: HangingDrops
@export var water: StillWater

## From 0, awake, to 1.
var depth := 0.0:
	set(value):
		depth = value
		_show()

@onready var _daylight: Color = atmosphere.sun.light_color


## Awaitable.
func fall_asleep(seconds: float) -> void:
	await create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(self, ^"depth", 1.0, seconds).finished


func _show() -> void:
	star.awake = 1.0 - depth
	starlight.awake = 1.0 - depth
	air.awake = 1.0 - depth
	atmosphere.dimming = lerpf(1.0, DIMMEST, depth)
	atmosphere.sun.light_color = _daylight.lerp(MOONLIGHT, depth)
	drops.falling = smoothstep(0.55, 1.0, depth)
	water.flowing = smoothstep(0.55, 1.0, depth)
