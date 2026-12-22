class_name Curtain
extends CanvasLayer
## Covers the picture with one colour, and writes a few words on it.

const FONT_SIZE := 54

var _cloth := ColorRect.new()
var _words := Label.new()


func _ready() -> void:
	layer = 5
	_cloth.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cloth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cloth.color = Color(1, 1, 1, 0)
	add_child(_cloth)
	_words.set_anchors_preset(Control.PRESET_FULL_RECT)
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_words.add_theme_font_override(&"font", Arcane.DISPLAY)
	_words.add_theme_font_size_override(&"font_size", FONT_SIZE)
	_words.modulate.a = 0.0
	add_child(_words)


## Draws it over the picture. Awaitable.
func close(color: Color, seconds: float) -> void:
	_cloth.color = Color(color, _cloth.color.a)
	await create_tween().tween_property(_cloth, ^"color:a", color.a, seconds).finished


func open(seconds: float) -> void:
	await create_tween().tween_property(_cloth, ^"color:a", 0.0, seconds).finished


## Lets the words appear, stay and go. Awaitable.
func say(words: String, ink: Color, seconds: float) -> void:
	const FADE := 0.7
	_words.text = words
	_words.add_theme_color_override(&"font_color", ink)
	var tween := create_tween()
	tween.tween_property(_words, ^"modulate:a", 1.0, FADE)
	tween.tween_interval(seconds)
	tween.tween_property(_words, ^"modulate:a", 0.0, FADE)
	await tween.finished
