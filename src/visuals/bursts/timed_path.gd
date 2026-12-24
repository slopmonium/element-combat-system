class_name TimedPath
extends RefCounted
## A way through places at given moments. It goes smoothly through all of them, and any of them
## can still move, as when somebody is to be met who runs.

var _moments: PackedFloat32Array = []
var _places: PackedVector3Array = []


func through(place: Vector3, moment: float) -> TimedPath:
	assert(_moments.is_empty() or moment > _moments[-1], "later than the one before")
	_moments.append(moment)
	_places.append(place)
	return self


func begins() -> float:
	return _moments[0]


func ends() -> float:
	return _moments[-1]


## Moves the place it begins at, and the one it ends at.
func begin_at(place: Vector3) -> void:
	_places[0] = place


func end_at(place: Vector3) -> void:
	_places[-1] = place


func at(moment: float) -> Vector3:
	var next := clampi(_moments.bsearch(moment, false), 1, _moments.size() - 1)
	var last := next - 1
	var gap := _moments[next] - _moments[last]
	var share := clampf((moment - _moments[last]) / gap, 0.0, 1.0)
	return _places[last].bezier_interpolate(_places[last] + _speed_at(last) * gap / 3.0, _places[next] - _speed_at(next) * gap / 3.0, _places[next], share)


## Metres a second at one of the places: from the one before it to the one after it.
func _speed_at(index: int) -> Vector3:
	var before := maxi(index - 1, 0)
	var after := mini(index + 1, _places.size() - 1)
	return (_places[after] - _places[before]) / (_moments[after] - _moments[before])
