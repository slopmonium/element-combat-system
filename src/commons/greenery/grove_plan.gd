class_name GrovePlan
## Where groves stand: anywhere in the lands but on roads, slopes, camps and clearings.

const EACH := 9
const SEED := 77
const NEAREST := 84.0
const FURTHEST := 172.0
const APART := 23.0
const REACH := 8.5
const TREES := Vector2i(4, 7)
const TREES_APART := 3.4
const SIZES := Vector2(1.1, 1.75)
## The steepest ground a tree stands on, as metres of height for each metre.
const STEEPEST := 0.5


## The middles of a land's groves, seen from above. Always the same ones.
static func groves(land: LandDefinition) -> Array[Vector2]:
	var chance := _chance(land.emblem)
	var result: Array[Vector2] = []
	for grove in land.groves:
		result.append(CommonsPlan.spot(land.emblem, grove.x, grove.y))
	for attempt in 600:
		if result.size() == EACH:
			break
		var out := sqrt(lerpf(NEAREST * NEAREST, FURTHEST * FURTHEST, chance.randf()))
		var at := CommonsPlan.spot(land.emblem, chance.randf_range(-0.56, 0.56) * out, out)
		if _is_free(at, land, REACH * 0.7) and result.all(func(other: Vector2) -> bool: return at.distance_to(other) > APART):
			result.append(at)
	return result


## The trees of a grove, as [Grove] takes them.
static func trees(middle: Vector2, land: LandDefinition) -> Array[Vector4]:
	var chance := _chance(hash(middle.round()))
	var low := CommonsRelief.height(middle)
	var wanted := chance.randi_range(TREES.x, TREES.y)
	var result: Array[Vector4] = []
	for attempt in 60:
		if result.size() == wanted:
			break
		var beside := Vector2.from_angle(chance.randf() * TAU) * sqrt(chance.randf()) * REACH
		if _is_free(middle + beside, land, 1.5) and result.all(func(other: Vector4) -> bool: return beside.distance_to(Vector2(other.x, other.y)) > TREES_APART):
			result.append(Vector4(beside.x, beside.y, CommonsRelief.height(middle + beside) - low, chance.randf_range(SIZES.x, SIZES.y)))
	return result


## The trees at the corners of the court, seen from its middle: out of the way of the roads.
static func around_court() -> Array[Vector4]:
	var chance := _chance(Emblem.COUNT)
	var result: Array[Vector4] = []
	for emblem in Emblem.ALL:
		var corner := Court.corner_after(emblem) * chance.randf_range(1.2, 1.3)
		var at := Vector2(corner.x, corner.z)
		result.append(Vector4(at.x, at.y, CommonsRelief.height(at) - CommonsPlan.RISE, chance.randf_range(1.25, 1.6)))
	result.remove_at(Emblem.Id.TORCH) # so that one can look out between the others
	return result


static func _is_free(at: Vector2, land: LandDefinition, room: float) -> bool:
	if CommonsPlan.land_at(at) != land.emblem or CommonsRelief.road(at) > 0.0 or at.length() > FURTHEST + REACH:
		return false
	return CommonsRelief.slope(at) < STEEPEST and not land.is_kept_clear(at, room)


static func _chance(seed: int) -> RandomNumberGenerator:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED + seed * 101
	return chance
