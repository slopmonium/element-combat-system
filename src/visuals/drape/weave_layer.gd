class_name WeaveLayer
extends DrapeLayer
## Another cloth that hangs around the body, under the one that asks.

## How it goes on above its joints, over the shoulders to the neck: heights, and how far it
## reaches there compared to its top row.
const YOKE_HEIGHTS: PackedFloat32Array = [0.0, 0.035, 0.078, 0.102, 0.114, 0.125]
const YOKE_REACHES: PackedFloat32Array = [1.0, 0.98, 0.87, 0.70, 0.49, 0.28]
## Whoever is further inside than this got there some other way than by falling onto it.
const DEEPEST := 0.16

var _weave: Weave
var _angles: PackedFloat32Array = []
## Height and distance from the middle for each point.
var _outline: PackedVector2Array = []
var _lowest: float
var _highest: float
var _widest: float
var _frame: Transform3D
var _to_frame: Transform3D


## [param frame] has its Y axis up through the middle of the body.
func _init(weave: Weave, frame: Transform3D) -> void:
	_weave = weave
	_outline.resize(weave.points.size())
	move(frame)
	for column in weave.columns:
		var place := _to_frame * weave.points[column * weave.size]
		_angles.append(fposmod(atan2(place.x, place.z), TAU))


func move(frame: Transform3D) -> void:
	_frame = frame
	_to_frame = frame.affine_inverse()
	_lowest = INF
	_highest = -INF
	_widest = 0.0
	for point in _weave.points.size():
		var place := _to_frame * _weave.points[point]
		var reach := Vector2(place.x, place.z).length()
		_outline[point] = Vector2(place.y, reach)
		_lowest = minf(_lowest, place.y)
		_highest = maxf(_highest, place.y)
		_widest = maxf(_widest, reach)


func way_out(place: Vector3, _column: int, thickness: float) -> Vector3:
	var here := _to_frame * place
	var out := Vector2(here.x, here.z).length()
	if out >= _widest + thickness or here.y < _lowest or here.y > _highest + YOKE_HEIGHTS[-1]:
		return Vector3.ZERO
	var angle := fposmod(atan2(here.x, here.z), TAU)
	for column in _angles.size():
		var next := (column + 1) % _angles.size()
		var step := angle_difference(_angles[column], _angles[next])
		var share := angle_difference(_angles[column], angle) / step
		if share < 0.0 or share >= 1.0:
			continue
		var one := _reach(column, here.y)
		var two := _reach(next, here.y)
		if one <= 0.0 and two <= 0.0:
			return Vector3.ZERO # below its hem
		var reach := lerpf(one if one > 0.0 else two, two if two > 0.0 else one, share) + thickness
		if out >= reach or out < reach - DEEPEST:
			return Vector3.ZERO
		return _frame.basis * (Vector3(here.x, 0, here.z) * (reach / maxf(out, 0.001) - 1.0))
	return Vector3.ZERO


## How far out a column is at a height, or 0 below its hem.
func _reach(column: int, height: float) -> float:
	var first := column * _weave.size
	var above := height - _outline[first].x
	if above > 0.0:
		if above > YOKE_HEIGHTS[-1]:
			return 0.0
		var step := YOKE_HEIGHTS.bsearch(above)
		var share := inverse_lerp(YOKE_HEIGHTS[step - 1], YOKE_HEIGHTS[step], above)
		return _outline[first].y * lerpf(YOKE_REACHES[step - 1], YOKE_REACHES[step], share)
	for point in range(first + 1, first + _weave.size):
		if height > _outline[point].x:
			var upper := _outline[point - 1]
			var lower := _outline[point]
			return lerpf(lower.y, upper.y, (height - lower.x) / maxf(upper.x - lower.x, 0.0001))
	return 0.0
