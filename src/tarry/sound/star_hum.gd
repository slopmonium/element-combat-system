class_name StarHum
extends Node
## The star can be heard wherever it shines, the nearer the louder, until it sleeps.

const FAR := 90.0
const NEAR := 9.0
const QUIET := -27.0
const LOUD := -11.0
const SILENT := -60.0

@export var stream: AudioStream
@export var star: FallenStar

var _player := AudioStreamPlayer.new()


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)


func _ready() -> void:
	_player.stream = stream
	_player.bus = &"Effects"
	_player.volume_db = QUIET
	_player.play()


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		var away := camera.global_position.distance_to(star.global_position)
		_player.volume_db = lerpf(SILENT, lerpf(LOUD, QUIET, smoothstep(NEAR, FAR, away)), star.awake)
