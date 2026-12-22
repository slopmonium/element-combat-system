class_name LoadingScreen
extends Control
## Covers the game until it is ready. It looks like web/loading.js, which the page shows
## before the game can draw anything: change both together.

const FADE := 0.35
## One pixel of the layout covers at least this many of the page's, so that phones can read it.
const SMALLEST := 0.8

@export var bar: ProgressLine
@export var caption: Label


func _ready() -> void:
	get_viewport().size_changed.connect(_fill_window)
	_fill_window()


## Nothing behind the screen hears about keys and clicks.
func _input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()


func show_progress(share: float, text: String) -> void:
	bar.share = share
	caption.text = text


func leave() -> void:
	set_process_input(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE)
	await tween.finished
	get_viewport().size_changed.disconnect(_fill_window)
	get_viewport().oversampling_override = 0.0


## The game may enlarge its interface while it loads. This one decides for itself.
func _fill_window() -> void:
	var window := get_window()
	var layout := Vector2(window.content_scale_size)
	var fitting := Vector2(window.size) / layout / DisplayServer.screen_get_scale()
	var enlarged := maxf(1.0, SMALLEST / minf(fitting.x, fitting.y))
	scale = Vector2.ONE * enlarged / window.content_scale_factor
	size = get_viewport_rect().size / scale
	window.oversampling_override = window.get_final_transform().get_scale().x * scale.x # keeps enlarged letters sharp
