class_name MusicDirector
extends Node
## Chooses the music: one track in peace, another in a fight.

@export var watch: FightWatch
@export var calm: MusicDeck
@export var fight: MusicDeck


func _ready() -> void:
	watch.began.connect(func() -> void: _change(calm, fight))
	watch.ended.connect(func() -> void: _change(fight, calm))


## Begins with the game's first frame and not with the scene, which stands still behind the
## loading screen for a while.
func _process(_delta: float) -> void:
	set_process(false)
	if not watch.is_fighting:
		calm.rise()


func _change(from: MusicDeck, to: MusicDeck) -> void:
	from.sink()
	to.rise()
