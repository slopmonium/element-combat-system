class_name PlainSounds
extends Node
## Plays cues that have no place in the world, such as the interface's. The menu pauses the
## game, so these do not stop for a pause. Leaving a place does silence them.

const PLAYERS := 8

var _turns := CueTurns.new()
var _players: Array[AudioStreamPlayer] = []


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	for index in PLAYERS:
		var player := AudioStreamPlayer.new()
		player.bus = &"Effects"
		_players.append(player)
		add_child(player)


func play(cue: SoundCue) -> void:
	var player := _idle_player()
	if cue == null or player == null or not is_inside_tree():
		return
	var stream := _turns.take(cue, Time.get_ticks_usec() / 1_000_000.0)
	if stream == null:
		return
	player.stream = stream
	player.volume_db = cue.volume
	player.pitch_scale = cue.any_pitch()
	player.play()


func _idle_player() -> AudioStreamPlayer:
	for player in _players:
		if not player.playing:
			return player
	return null
