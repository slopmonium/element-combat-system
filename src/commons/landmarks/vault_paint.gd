class_name VaultPaint
extends RefCounted
## Paints flat shapes on the inside of a ball, one over the other. A place there is said as how
## far right and how far up it is on the wall, for whoever stands in the middle and looks toward
## -Z.

## How far one coat lies over the one before, and how wide the pieces are that bend with the wall.
const COAT := 0.012
const PIECE := 0.7
const SMOOTH := 5

var part := PartMesh.new()

var _middle: Vector3
var _radius: float
var _larger: float
var _coats := 0


## [param larger] enlarges everything that is painted.
func _init(middle: Vector3, radius: float, larger := 1.0) -> void:
	_middle = middle
	_larger = larger
	_radius = radius


## A shape with corners.
func patch(outline: PackedVector2Array, color: Color) -> void:
	_coats += 1
	var box := Rect2(outline[0], Vector2.ZERO)
	for corner in outline:
		box = box.expand(corner)
	for column in range(floori(box.position.x / PIECE), ceili(box.end.x / PIECE)):
		for row in range(floori(box.position.y / PIECE), ceili(box.end.y / PIECE)):
			var at := Vector2(column, row) * PIECE
			var square: PackedVector2Array = [at, at + Vector2(PIECE, 0), at + Vector2(PIECE, PIECE), at + Vector2(0, PIECE)]
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(outline, square):
				_lay(piece, color)


## A round shape through a few points.
func blob(points: PackedVector2Array, color: Color) -> void:
	patch(_rounded(points), color)


func disc(at: Vector2, radius: float, color: Color, corners := 14) -> void:
	var outline: PackedVector2Array = []
	for corner in corners:
		outline.append(at + Vector2.from_angle(TAU * corner / corners) * radius)
	patch(outline, color)


## A brush stroke along a path, as wide to each side as [param widths] say.
func stroke(path: PackedVector2Array, widths: PackedFloat32Array, color: Color) -> void:
	var left: PackedVector2Array = []
	var right: PackedVector2Array = []
	var steps := (path.size() - 1) * SMOOTH
	for step in steps + 1:
		var along := float(step) / SMOOTH
		var ahead := (_through(path, minf(along + 0.05, path.size() - 1.0)) - _through(path, maxf(along - 0.05, 0.0))).normalized()
		var first := mini(int(along), path.size() - 2)
		var wide := maxf(lerpf(widths[first], widths[first + 1], along - first), 0.012)
		left.append(_through(path, along) + ahead.orthogonal() * wide)
		right.append(_through(path, along) - ahead.orthogonal() * wide)
	right.reverse()
	left.append_array(right)
	patch(left, color)


func _lay(piece: PackedVector2Array, color: Color) -> void:
	var first := part.vertices.size()
	for corner in piece:
		var turn := corner * _larger / _radius
		var way := Vector3(sin(turn.x) * cos(turn.y), sin(turn.y), -cos(turn.x) * cos(turn.y))
		part.vertices.append(_middle + way * (_radius - _coats * COAT))
		part.normals.append(-way)
		part.colors.append(color)
	var corners := Geometry2D.triangulate_polygon(piece)
	for index in range(0, corners.size(), 3):
		var a := corners[index]
		var b := corners[index + 1]
		var c := corners[index + 2]
		if (piece[b] - piece[a]).cross(piece[c] - piece[a]) > 0.0:
			var kept := b
			b = c
			c = kept
		part.indices.append_array([first + a, first + b, first + c])


static func _rounded(points: PackedVector2Array) -> PackedVector2Array:
	var result: PackedVector2Array = []
	for index in points.size():
		for step in SMOOTH:
			result.append(points[index].cubic_interpolate(points[(index + 1) % points.size()], points[index - 1], points[(index + 2) % points.size()], float(step) / SMOOTH))
	return result


static func _through(path: PackedVector2Array, along: float) -> Vector2:
	var first := clampi(int(along), 0, path.size() - 2)
	return path[first].cubic_interpolate(path[first + 1], path[maxi(first - 1, 0)], path[mini(first + 2, path.size() - 1)], along - first)
