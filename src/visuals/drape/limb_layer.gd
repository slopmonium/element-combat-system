class_name LimbLayer
extends DrapeLayer
## A part of the body, round and thinner toward one end.
##
## Cloth is only ever pushed to the side of it that it hangs on, even if the limb went right through
## between two pictures. The nearest side would often be the wrong one.

## Cloth on a limb that is raised toward it lies on top.
const ON_TOP := 0.6
## Cloth on the other side of a limb that points away from it hangs free. This is a cosine.
const POINTS_AWAY := -0.75
## The room between two limbs has a clear way out only for cloth that hangs beside it.
const BESIDE := 0.8
## Over this much of a turn a limb stops to concern a piece of cloth. All at once it would jump.
const FADING := 0.3

var _deepest: float
var _between: bool
var _spread: float
var _from: Vector3
var _way: Vector3
var _length_squared := 1.0
var _thick_from: float
var _thick_to: float
var _sides: PackedVector3Array = [] # which way is out, for each column, or zero
var _shares: PackedFloat32Array = [] # and how much each is pushed there


## Whoever is further than [param deepest] on the wrong side has no business with the limb.
## Cloth that is up to [param spread] beside it is held up too, as if stretched over it.
## [param between] is for the room between two limbs, which no cloth gets into from either side.
func _init(thick_from: float, thick_to: float, deepest: float, spread: float, between := false) -> void:
	_spread = spread
	_between = between
	_deepest = deepest
	_thick_from = thick_from
	_thick_to = thick_to


## [param outward] says for each column which way is away from the body.
func move(from: Vector3, to: Vector3, outward: PackedVector3Array, up: Vector3) -> void:
	_from = from
	_way = to - from
	_length_squared = maxf(_way.length_squared(), 0.0001)
	var along := _way.normalized()
	_sides.resize(outward.size())
	_shares.resize(outward.size())
	for column in outward.size():
		var out := outward[column]
		var toward := out.dot(along)
		var share := clampf((BESIDE - absf(toward) if _between else toward - POINTS_AWAY) / FADING, 0.0, 1.0)
		_shares[column] = share
		var rising := 0.0 if _between else ON_TOP * toward
		_sides[column] = (out + up * rising).slide(along).normalized() if share > 0.0 else Vector3.ZERO


func edge(column: int, thickness: float) -> Plane:
	var side := _sides[column]
	return Plane(side, _from.dot(side) + maxf(_thick_from, _thick_to) + thickness) if side else NOWHERE


func way_out(place: Vector3, column: int, thickness: float) -> Vector3:
	var side := _sides[column]
	if side == Vector3.ZERO:
		return side
	var share := (place - _from).dot(_way) / _length_squared
	if share < 0.0 or share > 1.0:
		return _around_end(place, side, share, thickness) * _shares[column]
	var away := place - _from - _way * share
	var out := away.dot(side)
	var thick := lerpf(_thick_from, _thick_to, share) + thickness
	var room := 1.0 - (away.length_squared() - out * out) / ((thick + _spread) * (thick + _spread))
	if room <= 0.0:
		return Vector3.ZERO
	var missing := thick * sqrt(room) - out
	return side * missing * _shares[column] if missing > 0.0 and missing < _deepest + thick else Vector3.ZERO


## Limbs end in half a ball, so that a bent knee is round. Cloth slides off it to any side.
func _around_end(place: Vector3, side: Vector3, share: float, thickness: float) -> Vector3:
	var thick := (_thick_from if share < 0.0 else _thick_to) + thickness
	var away := place - _from - (_way if share > 1.0 else Vector3.ZERO)
	var far := away.length()
	if far >= thick or far < 0.001 or away.dot(side) < 0.0:
		return Vector3.ZERO
	return away * (thick / far - 1.0)
