class_name MusicDirector
extends Node
## Chooses the music: one track in peace, another in a fight.

@export var watch: FightWatch
@export var calm: MusicDeck
@export var fight: MusicDeck


func _ready() -> void:
	watch.began.connect(func() -> void: _change(calm, fight))
	watch.ended.connect(func() -> void: _change(fight, calm))
	_begin()


## The first picture takes long to draw. Music that started before it would play to a loading
## screen, and browsers lose count of its position meanwhile.
func _begin() -> void:
	for frame in 2:
		await get_tree().process_frame
	if not watch.is_fighting:
		calm.rise()


func _change(from: MusicDeck, to: MusicDeck) -> void:
	from.sink()
	to.rise()
