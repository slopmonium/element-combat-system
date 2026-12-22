class_name TakeoverFanfare
extends Node
## A flourish when an ideology takes over the arena. The score steps back for it.

const HUSH := 11.0
## The score returns after this share of the flourish, while the rest rings out.
const HELD := 0.6

@export var battle: Battle
@export var score: ScoreLevel
@export var fanfare: MusicTrack

var _player := AudioStreamPlayer.new()


func _init() -> void:
	add_child(_player)


func _ready() -> void:
	_player.stream = fanfare.stream
	_player.volume_db = fanfare.volume
	_player.bus = &"Music"
	set_process(false)
	battle.compass.regime_changed.connect(func(_change: RegimeChange) -> void: _sound())


func _process(_delta: float) -> void:
	if not _player.playing or _player.get_playback_position() >= _player.stream.get_length() * HELD:
		score.release(&"fanfare")
		set_process(false)


func _sound() -> void:
	_player.play()
	score.hush(&"fanfare", HUSH)
	set_process(true)
