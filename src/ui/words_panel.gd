class_name WordsPanel
extends Control
## The words that someone left where the player is standing.

const TEXT_SIZE := 21
const LINE := 31.0
const FADE_SPEED := 3.2

var attention: Attention

var _lines: PackedStringArray = []
var _wanted: PackedStringArray = []
var _shown := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	attention.reading.connect(func(words: String) -> void:
		_wanted = words.split("\n") if words else PackedStringArray())


func _process(delta: float) -> void:
	var settled := _wanted == _lines
	if settled and (_shown >= 1.0 or _lines.is_empty()):
		return
	_shown = move_toward(_shown, 1.0 if settled else 0.0, delta * FADE_SPEED)
	if not settled and (_shown <= 0.0 or _lines.is_empty()):
		_lines = _wanted
		_shown = 0.0
	queue_redraw()


func _draw() -> void:
	if _lines.is_empty():
		return
	var tall := _lines.size() * LINE
	var middle := size / 2.0
	_draw_ribbon(middle, Vector2(minf(size.x / 2.0, 460.0), tall / 2.0 + 26.0))
	for index in _lines.size():
		var at := middle + Vector2(0, (index + 0.5) * LINE - tall / 2.0)
		ArcanePaint.text(self, Arcane.DISPLAY, at, _lines[index], TEXT_SIZE, Color(Arcane.FOREGROUND, _shown), ArcanePaint.CENTRE, 4)


func _draw_ribbon(middle: Vector2, half: Vector2) -> void:
	var solid := Color(Arcane.BACKGROUND, 0.62 * _shown)
	var clear := Color(Arcane.BACKGROUND, 0.0)
	for side: float in [-1.0, 1.0]:
		draw_polygon(
			[middle - Vector2(0, half.y), middle + Vector2(half.x * side, -half.y), middle + Vector2(half.x * side, half.y), middle + Vector2(0, half.y)],
			[solid, clear, clear, solid]
		)
