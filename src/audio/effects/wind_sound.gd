class_name WindSound
extends Node
## The wind over the island, louder and higher in the gusts that also bend the grass.

const QUIET := -22.0
const LOUD := -9.0
const SECONDS_TO_FOLLOW := 0.5

## None where the air stands still.
var stream: AudioStream

var _player := AudioStreamPlayer.new()
var _strength := 0.4


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)


func _ready() -> void:
	set_process(stream != null)
	if stream == null:
		return
	_player.stream = stream
	_player.bus = &"Effects"
	_player.volume_db = QUIET
	_player.play()


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var gust := clampf(Wind.gust(camera.global_position, Wind.now()) / 1.3, 0.0, 1.0)
	_strength = lerpf(_strength, gust, 1.0 - exp(-delta / SECONDS_TO_FOLLOW))
	_player.volume_db = lerpf(QUIET, LOUD, _strength)
	_player.pitch_scale = lerpf(0.88, 1.10, _strength)
