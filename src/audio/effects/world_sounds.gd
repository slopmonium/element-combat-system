class_name WorldSounds
extends Node3D
## Plays cues at places in the world. They fall silent while the game is paused.

const PLAYERS := 24
const FARTHEST := 60.0
const PANNING := 0.6

var _turns := CueTurns.new()
var _players: Array[AudioStreamPlayer3D] = []


func _ready() -> void:
	for index in PLAYERS:
		var player := AudioStreamPlayer3D.new()
		player.bus = &"Effects"
		player.max_distance = FARTHEST
		player.panning_strength = PANNING
		player.max_db = 0.0
		player.attenuation_filter_db = 0.0 # browsers cannot muffle distant sounds
		_players.append(player)
		add_child(player)


func play(cue: SoundCue, place: Vector3) -> void:
	var player := _idle_player()
	if cue == null or player == null:
		return
	var stream := _turns.take(cue, Time.get_ticks_usec() / 1_000_000.0)
	if stream == null:
		return
	player.stream = stream
	player.global_position = place
	player.unit_size = cue.carry
	player.volume_db = cue.volume
	player.pitch_scale = cue.any_pitch()
	player.play()


func _idle_player() -> AudioStreamPlayer3D:
	for player in _players:
		if not player.playing:
			return player
	return null
