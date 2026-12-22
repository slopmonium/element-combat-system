class_name EffectFactory
extends Node3D
## Makes the short-lived effects that combat visuals are composed from.

const ARC := preload("res://assets/shaders/arc.gdshader")
const RING := preload("res://assets/shaders/ring.gdshader")
const STAR := preload("res://assets/shaders/star.gdshader")
const PILLAR := preload("res://assets/shaders/pillar.gdshader")

const ARC_SEGMENTS := 20

var _quad := QuadMesh.new()
var _plane := PlaneMesh.new()
var _arcs: Dictionary[int, ArrayMesh] = {}


func _init() -> void:
	_quad.size = Vector2.ONE * 2.0
	_plane.size = Vector2.ONE * 2.0


func slash(at: Vector3, forward: Vector3, reach: float, arc_degrees: float, color: Color, tilt: float, reverse: bool) -> void:
	var effect := OneShotEffect.new(_arc_mesh(minf(arc_degrees, 350.0)), ARC, 0.26).with(&"color", color)
	add_child(effect)
	var facing := Basis.looking_at(forward) * Basis(Vector3.FORWARD, tilt)
	effect.global_transform = Transform3D(facing.scaled_local(Vector3(-reach if reverse else reach, 1.0, reach)), at)


func star(at: Vector3, size: float, color: Color, seconds := 0.22, turn := 0.0) -> void:
	var effect := OneShotEffect.new(_quad, STAR, seconds).with(&"color", color).with(&"turn", turn)
	add_child(effect)
	effect.global_position = at
	effect.scale = Vector3.ONE * size


func ring(at: Vector3, radius: float, color: Color, seconds := 0.55, thickness := 0.16) -> void:
	var effect := OneShotEffect.new(_plane, RING, seconds).with(&"color", color).with(&"thickness", thickness)
	add_child(effect)
	effect.global_position = Vector3(at.x, 0.06, at.z)
	effect.scale = Vector3.ONE * radius


func pillar(at: Vector3, radius: float, color: Color, second: Color, seconds := 0.8) -> void:
	var tube := CylinderMesh.new()
	tube.top_radius = radius * 0.7
	tube.bottom_radius = radius
	tube.height = 7.0
	tube.cap_top = false
	tube.cap_bottom = false
	var effect := OneShotEffect.new(tube, PILLAR, seconds).with(&"color", color).with(&"second_color", second)
	add_child(effect)
	effect.global_position = Vector3(at.x, 3.5, at.z)


## A flat fan around -Z with a radius of 1.
func _arc_mesh(degrees: float) -> ArrayMesh:
	var key := roundi(degrees)
	if _arcs.has(key):
		return _arcs[key]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for step in ARC_SEGMENTS + 1:
		var along := float(step) / ARC_SEGMENTS
		var angle := deg_to_rad(degrees) * (0.5 - along)
		var direction := Vector3(-sin(angle), 0.0, -cos(angle))
		tool.set_uv(Vector2(along, 0.0))
		tool.add_vertex(direction * 0.42)
		tool.set_uv(Vector2(along, 1.0))
		tool.add_vertex(direction)
	_arcs[key] = tool.commit()
	return _arcs[key]
