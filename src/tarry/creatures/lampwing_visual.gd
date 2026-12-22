class_name LampwingVisual
extends CreatureVisual
## A moth as large as a dog, pale as dust, with two rings on its wings that look like lamps.

const HOVER := 1.25
const FUR := Color("cfc6da")
const FUR_DARK := Color("7d6a92")
const WING := Color("b9aecb")
const WING_EDGE := Color("6f5d88")
const EYE := Color("2c2440")
const BEAT := 11.0

var _body := Node3D.new()
var _wings: Array[Node3D] = []


func _build() -> void:
	_material.set_shader_parameter(&"tint", Color("f0a63c"))
	add_child(_body)
	_piece("lampwing_body", _shape_body, _body)
	for side: float in [-1.0, 1.0]:
		for hind: bool in [false, true]:
			var hinge := Node3D.new()
			hinge.position = Vector3(side * 0.12, 0.10, 0.10 if hind else -0.10)
			_body.add_child(hinge)
			_piece("lampwing_wing_%s_%s" % ["right" if side > 0.0 else "left", "hind" if hind else "fore"], _shape_wing.bind(side, hind), hinge)
			_wings.append(hinge)


func _move(delta: float) -> void:
	var high := HOVER + 0.13 * sin(seconds * 2.1) + 0.07 * sin(seconds * 3.7)
	var tilt := -14.0 * clampf(pace, 0.0, 1.0)
	var ahead := 0.0
	var beat := BEAT
	var spread := 0.0
	var back := windup * (1.0 - strike)
	var blow := strike * (1.0 - recovery)
	match action:
		&"dive":
			# Up and back, then down onto its foe, head first.
			high += 0.75 * back - 0.55 * blow
			ahead = 0.35 * back - 0.55 * blow
			tilt += 34.0 * back - 48.0 * blow
			spread = 0.9 * back - 0.5 * blow
			beat = lerpf(BEAT, 4.0, back)
		&"gust":
			# Wings thrown wide behind it, then clapped together.
			high += 0.25 * back
			tilt += 26.0 * back - 16.0 * blow
			spread = 1.25 * back - 1.1 * blow
			beat = lerpf(BEAT, 24.0, back)
	if helpless:
		high *= 0.5 + 0.05 * sin(seconds * 13.0)
		tilt = 28.0 * sin(seconds * 8.0)
		beat = 26.0
	if gone >= 0.0:
		# Off into the night, as if it had thought of something else.
		high += gone * gone * 2.4
		ahead -= gone * 1.2
		tilt = -20.0
		beat = 17.0
		_body.scale = Vector3.ONE * clampf(1.6 - gone * 0.6, 0.01, 1.0)
	_body.position = Vector3(0.10 * sin(seconds * 1.3), high, ahead) + give()
	_body.rotation_degrees = _body.rotation_degrees.lerp(Vector3(tilt, 0, 9.0 * sin(seconds * 1.7)), 1.0 - exp(-16.0 * delta))
	for index in _wings.size():
		var side := -1.0 if index < 2 else 1.0
		var hind := index % 2 == 1
		var stroke := sin(seconds * beat - (0.5 if hind else 0.0)) * (0.62 if not hind else 0.45)
		_wings[index].rotation = Vector3(0, side * (-0.16 if hind else 0.10), side * (0.25 + spread + stroke))


## Faces -Z.
func _shape_body() -> PartMesh:
	var part := PartMesh.new()
	var belly := PartMesh.new().loft([[-0.42, 0.01, 0.01], [-0.34, 0.07, 0.07], [-0.16, 0.13, 0.12], [0.02, 0.15, 0.14], [0.14, 0.17, 0.16], [0.26, 0.12, 0.12], [0.30, 0.01, 0.01]], FUR, 12,
		[FUR_DARK, FUR_DARK, FUR, FUR_DARK.lightened(0.15), FUR, FUR.lightened(0.2), FUR.lightened(0.2)] as Array[Color])
	part.merge(belly, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.ZERO))
	# A collar of fur, and a head that is mostly eyes.
	for tuft in 11:
		var turn := TAU * tuft / 11.0
		var out := Vector3(cos(turn), sin(turn), 0)
		part.strand(out * 0.10 + Vector3(0, 0, -0.16), out * 0.2 + Vector3(0, 0, -0.18), out * 0.25 + Vector3(0, 0, -0.06), 0.10, FUR.lightened(0.25), Vector3.FORWARD, 0.4, 0.3)
	part.ball(0.13, FUR, Vector3(0, 0.03, -0.34))
	for side: float in [-1.0, 1.0]:
		part.ball(0.085, EYE, Vector3(side * 0.085, 0.05, -0.40))
		part.ball(0.024, Color("fff0c8"), Vector3(side * 0.095, 0.09, -0.475))
		# Antennae like feathers.
		var root := Vector3(side * 0.05, 0.14, -0.38)
		var tip := Vector3(side * 0.34, 0.40, -0.56)
		part.sweep([root, root.lerp(tip, 0.5) + Vector3(0, 0.09, 0), tip], [0.02, 0.016, 0.006], FUR_DARK, Vector3.FORWARD, 1.0, 5)
		for barb in 6:
			var on := root.lerp(tip, 0.25 + barb * 0.13) + Vector3(0, 0.07 * (1.0 - absf(barb - 2.0) / 4.0), 0)
			part.strand(on, on + Vector3(side * 0.02, 0.06, 0.02), on + Vector3(-side * 0.03, 0.12 - barb * 0.012, 0.04), 0.03, FUR_DARK, Vector3.FORWARD, 0.4)
		for leg in 3:
			var hip := Vector3(side * 0.08, -0.10, -0.18 + leg * 0.11)
			part.sweep([hip, hip + Vector3(side * 0.12, -0.10, 0.02), hip + Vector3(side * 0.06, -0.26, 0.10)], [0.022, 0.016, 0.006], FUR_DARK, Vector3.FORWARD, 1.0, 5)
	return part


## Reaches out along X from its hinge.
func _shape_wing(side: float, hind: bool) -> PartMesh:
	var outline: PackedVector2Array = []
	if hind:
		outline = [Vector2(0.0, -0.10), Vector2(0.34, -0.14), Vector2(0.62, 0.02), Vector2(0.66, 0.30), Vector2(0.48, 0.56), Vector2(0.26, 0.60), Vector2(0.08, 0.34), Vector2(0.0, 0.12)]
	else:
		outline = [Vector2(0.0, -0.10), Vector2(0.30, -0.34), Vector2(0.72, -0.50), Vector2(1.08, -0.42), Vector2(1.10, -0.16), Vector2(0.88, 0.08), Vector2(0.52, 0.22), Vector2(0.16, 0.20), Vector2(0.0, 0.10)]
	var part := PartMesh.new()
	_sheet(part, outline, side, 1.0, 0.0, WING_EDGE)
	_sheet(part, outline, side, 0.86, 0.012, WING)
	var ring := Vector3(side * (0.40 if hind else 0.70), 0.0, 0.24 if hind else -0.17)
	var size := 0.10 if hind else 0.15
	for face: float in [-1.0, 1.0]:
		part.cone(size, size, 0.004, WING_EDGE, ring + Vector3.UP * face * 0.018)
		part.cone(size * 0.72, size * 0.72, 0.004, Color(FigurePaint.glow(1.0)), ring + Vector3.UP * face * 0.021)
		part.cone(size * 0.34, size * 0.34, 0.004, EYE, ring + Vector3.UP * face * 0.024)
	return part


## A thin slab in the shape of [param outline], drawn in toward its middle.
func _sheet(part: PartMesh, outline: PackedVector2Array, side: float, share: float, thick: float, color: Color) -> void:
	var middle := Vector2.ZERO
	for point in outline:
		middle += point / outline.size()
	for face: float in [-1.0, 1.0]:
		var start := part.vertices.size()
		for point in outline:
			var at := middle.lerp(point, share)
			part.vertices.append(Vector3(at.x * side, face * (0.006 + thick), at.y))
			part.normals.append(Vector3.UP * face)
			part.colors.append(color)
		for index in range(1, outline.size() - 1):
			var flips := (face > 0.0) == (side > 0.0)
			part.indices.append_array([start, start + index, start + index + 1] if flips else [start, start + index + 1, start + index])
