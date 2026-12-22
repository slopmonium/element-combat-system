class_name MusicDeck
extends Node
## Plays one track, coming and going softly and picking up where it left off. It keeps to
## real time, so neither a pause nor a freeze touches it.

const BUS := &"Score"

@export var track: MusicTrack

var player := AudioStreamPlayer.new()

var _memory := MusicMemory.new()
var _time := Stopwatch.new(INF)
var _wanted := false
var _level := 0.0
var _resting := 0.0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player)


func _ready() -> void:
	player.stream = track.stream
	player.bus = BUS


func rise() -> void:
	if _wanted:
		return
	_wanted = true
	_resting = 0.0
	if not player.playing:
		player.volume_db = -80.0
		player.play(_memory.place(_now(), track.remembered))


func sink() -> void:
	if not _wanted:
		return
	_wanted = false
	_memory.leave(player.get_playback_position() if player.playing else 0.0, _now())


func _process(_delta: float) -> void:
	var seconds := _time.lap()
	_level = move_toward(_level, 1.0 if _wanted else 0.0, seconds / (track.fade_in if _wanted else track.fade_out))
	if player.playing:
		player.volume_db = track.volume + linear_to_db(maxf(sin(_level * PI / 2.0), 0.0001))
		if _level <= 0.0 and not _wanted:
			player.stop()
	elif _wanted:
		_rest(seconds)


## The piece has ended. It begins again after some quiet.
func _rest(seconds: float) -> void:
	_resting += seconds
	if _resting >= track.rest:
		_resting = 0.0
		player.play()


static func _now() -> float:
	return Time.get_ticks_usec() / 1_000_000.0
