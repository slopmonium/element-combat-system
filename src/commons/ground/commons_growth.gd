class_name CommonsGrowth
extends RefCounted
## What covers the ground of the Commons at any place: turf or bare earth, how thick grass and
## flowers stand, and the colours of the land it belongs to.

## Where the ground is so steep that turf gives way, as metres of height for each metre.
const STEEP := Vector2(0.6, 0.95)
## Grass ends earlier, or its tufts would be drawn out along a cliff.
const CLIMBING := Vector2(0.4, 0.7)
## Lands blend into each other over this share of the way to the next one's middle.
const BLEND := 0.16
const TALL_REACH := 0.62

var _lands: Dictionary[Emblem.Id, LandDefinition] = {}
var _noise := FastNoiseLite.new()


func _init(lands: Array[LandDefinition]) -> void:
	for land in lands:
		_lands[land.emblem] = land
	_noise.seed = 5
	_noise.frequency = 0.03


## 1 where turf covers the earth, 0 where it is bare. [param slope] is the rise per metre.
func cover(at: Vector2, slope: float) -> float:
	var bare := maxf(CommonsRelief.road(at) * 0.95, smoothstep(STEEP.x, STEEP.y, slope))
	if at.length() < CommonsPlan.TOP:
		bare = maxf(bare, 1.0 if Court.ring_distance(at) < Court.APOTHEM + 1.5 else 0.0)
	return 1.0 - maxf(bare, _trodden(at))


## Red is grass, green flowers among it, blue tall grass, as grass.gdshader reads it.
func plants(at: Vector2, slope: float) -> Color:
	var share := at.length() / CommonsPlan.shape().edge(at.angle())
	var thick := smoothstep(0.45, 0.95, cover(at, slope)) * smoothstep(0.975, 0.95, share) * smoothstep(CLIMBING.y, CLIMBING.x, slope)
	if thick <= 0.0:
		return Color.BLACK
	var land := _lands[CommonsPlan.land_at(at)]
	var patch := _noise.get_noise_2dv(at) * 0.5 + 0.5
	var tall := land.tall_grass * smoothstep(TALL_REACH, TALL_REACH + 0.1, patch + land.tall_grass * 0.3) * smoothstep(CommonsPlan.FOOT, CommonsPlan.RING + 8.0, at.length())
	return Color(0.85 * thick * (1.0 - tall), clampf(land.flowers * (1.6 - patch * 1.6), 0.0, 1.0) * thick, tall * thick)


## What the colours of turf and grass are multiplied by.
func tint(at: Vector2) -> Color:
	var turn := fposmod((at.angle() + PI / 2.0) / (TAU / Emblem.COUNT), Emblem.COUNT)
	var here := roundi(turn) % Emblem.COUNT
	var beside := turn - roundf(turn) # half a step is the border
	var next := posmod(here + (1 if beside > 0.0 else -1), Emblem.COUNT)
	var mixed := _tint_of(here).lerp(_tint_of(next), 0.5 * smoothstep(0.5 - BLEND, 0.5, absf(beside)))
	return Color.WHITE.lerp(mixed, smoothstep(CommonsPlan.TOP, CommonsPlan.RING + 6.0, at.length()))


## Nothing grows where people camp, or where a landmark has a floor.
func _trodden(at: Vector2) -> float:
	var emblem := CommonsPlan.land_at(at)
	var worn := 0.0
	for camp in _lands[emblem].camps:
		if camp.travels or camp.leaves_grass:
			continue
		var away := at.distance_to(CommonsPlan.spot(emblem, camp.at.x, camp.at.y))
		worn = maxf(worn, smoothstep(camp.wide + 2.0, camp.wide - 2.5, away) * 0.9)
	for floor in _lands[emblem].bare:
		worn = maxf(worn, smoothstep(floor.z + 0.8, floor.z - 0.8, at.distance_to(CommonsPlan.spot(emblem, floor.x, floor.y))))
	for trail in _lands[emblem].trails:
		if trail.is_worn():
			worn = maxf(worn, smoothstep(trail.worn + 1.0, trail.worn - 0.6, trail.distance_to(CommonsPlan.within(emblem, at))) * 0.85)
	return worn


func _tint_of(emblem: int) -> Color:
	return _lands[emblem as Emblem.Id].tint
