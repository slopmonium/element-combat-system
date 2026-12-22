class_name StarFall
extends Node
## What happens if the last lamp goes out too early: for a moment, the star goes on falling.
## Then it is as it was.

const FALL := 26.0
const DUSK := Color("2a2440")

signal began
signal ended

@export var star: FallenStar
@export var curtain: Curtain

var is_falling := false


## Awaitable. [param while_blind] is called while nobody can see anything.
func play(while_blind: Callable) -> void:
	is_falling = true
	began.emit()
	var home := star.position
	var fall := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_interval(0.35)
	fall.tween_property(star, ^"position:y", home.y - FALL, 1.0)
	await get_tree().create_timer(0.75, false).timeout
	await curtain.close(Color("fff6dd"), 0.55)
	fall.kill()
	star.position = home
	while_blind.call()
	await curtain.say("Not yet.", DUSK, 1.5)
	is_falling = false
	ended.emit()
	await curtain.open(1.6)
