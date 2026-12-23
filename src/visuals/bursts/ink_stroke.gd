class_name InkStroke
extends ShowPiece
## One long stroke of a brush in the air, bent around whoever writes it.

const INK := preload("res://assets/shaders/effects/ink_stroke.gdshader")
const STEPS := 36


## It runs from the writer's left to their right, -Z being ahead. The [param sweep] is in
## degrees.
func _init(radius: float, height: float, width: float, sweep: float, color: Color) -> void:
	super(_arc(radius, height, width, deg_to_rad(sweep)), INK)
	with(&"color", color).with(&"long", radius * deg_to_rad(sweep) / width).with(&"written", 0.0)


func show_moment(written: float, torn: float) -> void:
	visible = written > 0.0 and torn < 1.0
	with(&"written", written).with(&"torn", torn)


## It rises a little toward its end, as handwriting does.
static func _arc(radius: float, height: float, width: float, sweep: float) -> ArrayMesh:
	const RISE := 0.45
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for step in STEPS + 1:
		var along := float(step) / STEPS
		var angle := (along - 0.5) * sweep
		var spot := Vector3(sin(angle) * radius, height + (along - 0.5) * RISE, -cos(angle) * radius)
		for side: float in [0.0, 1.0]:
			tool.set_uv(Vector2(along, 1.0 - side))
			tool.add_vertex(spot + Vector3.UP * (side - 0.5) * width)
	return tool.commit()
