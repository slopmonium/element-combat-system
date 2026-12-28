class_name Weave
extends RefCounted
## Cloth as a net of points: columns that hang from pinned places, side by side. It knows nothing
## of skeletons. Points are numbered column by column, each from its pinned place down.

const ROUNDS := 2
## In one step no point gets faster than this.
const FASTEST := 14.0
## How much of a gap between two columns closes in a round.
const YIELDING := 0.35
## How much stays as speed when a point is put somewhere, by the body, its neighbours or its seam.
## With all of it cloth would bounce, and flutter where they disagree.
const BOUNCE := 0.15

## How strongly a shape is held that wind has opened, and how far its columns then part.
const OPENED_HOLD := 260.0
const OPENED_GAP := 9.0

var points: PackedVector3Array = []
## From 0 to 1, how far wind holds it open in its shape, and how far it may point up and part
## like a pennant. Set these before a step.
var opened := 0.0
var freed := 0.0
var columns: int
var size: int ## points in a column
## Which way is along the hem, for each column. Set these before a step.
var sides: PackedVector3Array = []

var _fabric: DrapeFabric
var _closed: bool
var _speeds: PackedVector3Array = []
var _pushed: PackedVector3Array = [] # how far each was put somewhere in this step
var _lengths: PackedFloat32Array = [] # up to the point above
var _gaps: PackedFloat32Array = [] # over to the next column
var _holds: PackedFloat32Array = [] # for each row
var _thickness: PackedFloat32Array = [] # the same
var _thickest := -INF


## [param shape] are the points as modelled. A [param closed] one goes all around the body.
func _init(fabric: DrapeFabric, shape: PackedVector3Array, in_columns: int, closed: bool) -> void:
	_fabric = fabric
	_closed = closed
	columns = in_columns
	size = shape.size() / columns
	_lengths.resize(shape.size())
	_gaps.resize(shape.size())
	for point in shape.size():
		_lengths[point] = shape[point].distance_to(shape[point - 1]) if point % size else 0.0
		_gaps[point] = shape[point].distance_to(shape[_next_to(point)])
	for row in size:
		_holds.append(lerpf(fabric.hold_top, fabric.hold_hem, sqrt(float(maxi(row - 1, 0)) / maxi(size - 2, 1))))
		_thickness.append(fabric.thickness + fabric.flared * sqrt(float(maxi(row - 1, 0)) / maxi(size - 2, 1)))
		_thickest = maxf(_thickest, _thickness[row])
	settle(shape)


## Puts it into a shape at once.
func settle(shape: PackedVector3Array) -> void:
	points = shape.duplicate()
	_speeds.resize(points.size())
	_speeds.fill(Vector3.ZERO)


## [param shape] is where the points would be if it was stiff, the pinned ones among them.
## [param shift] takes places from where the body was before to where they are for it now, and
## [param push] is what pulls at it besides its shape, as an acceleration. [param up] is away from
## the ground.
func step(delta: float, shape: PackedVector3Array, shift: Transform3D, push: Vector3, up: Vector3, layers: Array[DrapeLayer]) -> void:
	var before := _carried_along(shape, shift)
	var keeping := exp(-_fabric.drag * delta)
	_pushed.resize(points.size())
	_pushed.fill(Vector3.ZERO)
	for point in points.size():
		if point % size == 0:
			points[point] = shape[point]
			continue
		var speed := shift.basis * _speeds[point] * keeping + (push + (shape[point] - before[point]) * lerpf(_holds[point % size], OPENED_HOLD, opened)) * delta
		points[point] = before[point] + speed.limit_length(FASTEST) * delta
		var side := sides[point / size]
		_push(point, side * ((shape[point] - points[point]).dot(side) * _fabric.sewn))
	var edges := _edges_of(layers)
	for round in ROUNDS:
		_keep_lengths(0.35, up)
		if _fabric.widest > 0.0:
			_keep_gaps()
		_keep_round(shape)
		_lie_on(layers, edges)
	_keep_lengths(0.0, up)
	_keep_round(shape)
	for point in points.size():
		_speeds[point] = (points[point] - before[point] - _pushed[point] * (1.0 - BOUNCE)) / delta


## Which way the cloth faces between a point and the one below it, by what hangs beside them.
func facing(point: int) -> Vector3:
	var column := point / size
	var row := point % size
	var one := (posmod(column - 1, columns) if _closed else maxi(column - 1, 0)) * size + row
	var other := ((column + 1) % columns if _closed else mini(column + 1, columns - 1)) * size + row
	var across := points[other] + points[other + 1] - points[one] - points[one + 1]
	return across.cross(points[point + 1] - points[point]).normalized()


## Where the points are before anything pulls at them, as the body now sees them.
func _carried_along(shape: PackedVector3Array, shift: Transform3D) -> PackedVector3Array:
	var before := points.duplicate()
	for point in points.size():
		before[point] = (shift * points[point]).lerp(points[point], _fabric.carried) if point % size else shape[point]
	return before


## [param lifting] is how much the upper of two points gives way. The pinned ones never do.
func _keep_lengths(lifting: float, up: Vector3) -> void:
	for point in points.size():
		var row := point % size
		if row == 0:
			continue
		var way := points[point] - points[point - 1]
		var hanging := way - up * maxf(way.dot(up) - lerpf(_fabric.steepest, 1.0, freed) * _lengths[point], 0.0)
		var off := way - hanging * (_lengths[point] / maxf(hanging.length(), 0.0001))
		var lifted := lifting if row > 1 else 0.0
		points[point] -= off * (1.0 - lifted)
		if lifted > 0.0:
			points[point - 1] += off * lifted


## Spreads a sharp bend over several joints. What hangs from a pinned point leaves it about as modelled.
func _keep_round(shape: PackedVector3Array) -> void:
	if _fabric.most_bent <= 0.0:
		return
	var most := deg_to_rad(_fabric.most_bent)
	for point in points.size():
		var row := point % size
		if row == 0:
			continue
		var straight := shape[point] - shape[point - 1] if row == 1 else points[point - 1] - points[point - 2]
		var way := points[point] - points[point - 1]
		var bend := straight.angle_to(way)
		if bend > most:
			var axis := straight.cross(way)
			if axis.length_squared() > 1e-10:
				_push(point, way.rotated(axis.normalized(), most - bend) - way)


func _keep_gaps() -> void:
	for point in points.size() if _closed else points.size() - size:
		if point % size == 0:
			continue
		var other := _next_to(point)
		var way := points[other] - points[point]
		var gap := maxf(way.length(), 0.0001)
		var wanted := clampf(gap, _gaps[point] * _fabric.closest, _gaps[point] * lerpf(_fabric.widest, OPENED_GAP, opened))
		if wanted != gap:
			var off := way * ((1.0 - wanted / gap) * YIELDING)
			_push(point, off)
			_push(other, -off)


## How far each layer matters to each column, layer by layer. They stay where they are for a step.
func _edges_of(layers: Array[DrapeLayer]) -> Array[Plane]:
	var edges: Array[Plane] = []
	for layer in layers:
		for column in columns:
			edges.append(layer.edge(column, _thickest))
	return edges


## Looks at the points, and between them too, as a knee may be there. Not just below the pinned
## ones: those are inside the body, and cloth would stand out in a bulge to keep clear of it.
func _lie_on(layers: Array[DrapeLayer], edges: Array[Plane]) -> void:
	var linked := _fabric.widest > 0.0
	for column in columns:
		var first := column * size
		var other := (column + 1) % columns * size - first
		var has_other := linked and (_closed or column < columns - 1)
		for number in layers.size():
			var edge := edges[number * columns + column]
			if edge == DrapeLayer.NOWHERE:
				continue
			var layer := layers[number]
			for point in range(first + 1, first + size):
				var place := points[point]
				if not edge.is_point_over(place):
					var off := layer.way_out(place, column, _thickness[point % size])
					if off:
						_push(point, off)
				if point > first + 1:
					place = (points[point] + points[point - 1]) * 0.5
					if not edge.is_point_over(place):
						var off := layer.way_out(place, column, _thickness[point % size])
						if off:
							_push(point, off)
							_push(point - 1, off)
				if has_other:
					place = (points[point] + points[point + other]) * 0.5
					if not edge.is_point_over(place):
						var off := layer.way_out(place, column, _thickness[point % size])
						if off:
							_push(point, off)
							_push(point + other, off)


func _push(point: int, off: Vector3) -> void:
	points[point] += off
	_pushed[point] += off


func _next_to(point: int) -> int:
	return (point + size) % (columns * size)
