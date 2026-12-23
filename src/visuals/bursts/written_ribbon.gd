class_name WrittenRibbon
extends ShowPiece
## A band of glowing writing that winds around a point. Several turns that climb make a coil.

const WRITING := preload("res://assets/shaders/effects/writing.gdshader")
const SCRIPT: Texture2D = preload("res://assets/textures/writing.png")
## The writing's own proportions.
const LINE_SHAPE := 8.0
const STEPS_PER_TURN := 40


## [param radii] and [param heights] are those at its beginning and its end.
func _init(radii: Vector2, heights: Vector2, turns: float, lines: int, line_height: float) -> void:
	var width := line_height * lines
	super(_band(radii, heights, turns, width), WRITING)
	var length := TAU * (radii.x + radii.y) / 2.0 * turns
	with(&"script", SCRIPT).with(&"lines", float(lines)).with(&"repeats", maxf(roundf(length / (line_height * LINE_SHAPE)), 1.0)).with(&"written", 0.0)


func show_moment(written: float, fading: float) -> void:
	visible = written > 0.0 and fading < 1.0
	with(&"written", written).with(&"fading", fading)


static func _band(radii: Vector2, heights: Vector2, turns: float, width: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var steps := ceili(STEPS_PER_TURN * turns)
	for step in steps + 1:
		var along := float(step) / steps
		var angle := along * TAU * turns
		var spot := Vector3(-sin(angle), 0.0, -cos(angle)) * lerpf(radii.x, radii.y, along) + Vector3.UP * lerpf(heights.x, heights.y, along)
		for side: float in [0.0, 1.0]:
			tool.set_uv(Vector2(along, 1.0 - side))
			tool.add_vertex(spot + Vector3.UP * (side - 0.5) * width)
	return tool.commit()
