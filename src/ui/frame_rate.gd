class_name FrameRate
extends Label
## Frames a second and what one frame takes, for those who asked to see it.

const INTERVAL := 0.5

var settings: GraphicsSettings

var _until_update := 0.0


func _ready() -> void:
	settings.changed.connect(_refresh)
	_refresh()


func _process(delta: float) -> void:
	_until_update -= delta / maxf(Engine.time_scale, 0.01)
	if _until_update > 0.0:
		return
	_until_update = INTERVAL
	var rate := maxf(Engine.get_frames_per_second(), 1.0)
	text = "%d fps  %.1f ms" % [rate, 1000.0 / rate]


func _refresh() -> void:
	visible = settings.display.show_frame_rate
	set_process(visible)
