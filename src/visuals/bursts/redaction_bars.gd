class_name RedactionBars
extends Node3D
## Black bars that cross out one fighter, as a censor would. They always face the camera.

const INK := preload("res://assets/shaders/effects/ink_stroke.gdshader")
## Where each one lies, as a share of the fighter's height, how long and how wide it is in
## metres, and how much later than the first it comes, in seconds.
const BARS: Array[Vector4] = [Vector4(0.90, 1.5, 0.30, 0.0), Vector4(0.62, 2.1, 0.40, 0.05), Vector4(0.30, 1.7, 0.32, 0.10)]
const WRITING := 0.09

var _victim: Actor
var _bars: Array[ShowPiece] = []


func _init(victim: Actor, color: Color) -> void:
	_victim = victim
	for bar in BARS:
		var piece := ShowPiece.new(QuadMesh.new(), INK).with(&"color", color).with(&"long", bar.y / bar.z).with(&"facing_camera", true)
		piece.scale = Vector3(bar.y, bar.z, 1.0)
		piece.sorting_offset = 3.0
		_bars.append(piece)
		add_child(piece)


## [param since] are the seconds since the first bar was begun.
func show_moment(since: float, torn: float) -> void:
	for index in _bars.size():
		var written := share(since - BARS[index].w)
		_bars[index].visible = written > 0.0 and torn < 1.0
		_bars[index].with(&"written", written).with(&"torn", torn)
		if is_instance_valid(_victim):
			_bars[index].global_position = _victim.get_global_transform_interpolated().origin + Vector3.UP * _victim.definition.height * BARS[index].x


static func share(since: float) -> float:
	return clampf(since / WRITING, 0.0, 1.0)
