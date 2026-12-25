class_name TarryGrowth
## Where in the valley grass, flowers and grain grow, and where it is bare: under houses, on
## paving, and wherever people walk a lot.

const GRASS := Color(0.85, 0.05, 0.0)
const SHORT := Color(0.55, 0.10, 0.0)
const FLOWERS := Color(0.95, 0.38, 0.0)
const GRAIN := Color(0.0, 0.0, 1.0)

## The harvest was not brought in yet.
const GRAIN_FIELDS: Array[Rect2] = [Rect2(13, 64, 40, 34), Rect2(-62, 24, 13, 26), Rect2(48, -8, 22, 30)]
const FLOWER_FIELDS: Array[Rect2] = [Rect2(-40, 62, 30, 34), Rect2(22, 8.5, 18, 12), Rect2(-60, -11, 26, 13), Rect2(24, -9, 20, 8), Rect2(28, 24, 18, 5)]
## Sheds and houses with a place of their own, and the walks behind the terrace walls.
const FLOORS: Array[Rect2] = [Rect2(5.4, 33.0, 6.6, 7.2), Rect2(-47.6, 41.2, 17.4, 8.0), Rect2(-58.5, 3.4, 33.4, 6.0), Rect2(29.9, -4.4, 10.8, 8.0), Rect2(31.6, -9.0, 2.8, 5.4), Rect2(26, 13.9, 8.6, 5.0)]


static var _ground: PastureGround


## The whole valley, for its [Pasture].
static func ground() -> PastureGround:
	if _ground == null:
		var area := TarryLand.AREA
		_ground = PastureGround.new()
		_ground.lie = ImageTexture.create_from_image(ReadyMade.take("tarry_lie", TarryLand.lie) as Image)
		_ground.lie_from = Vector3(area.position.x, area.position.y, TarryLand.CELL)
		_ground.growth = map().texture()
		_ground.growth_from = Vector4(area.position.x, area.position.y, area.size.x, area.size.y)
		_ground.grass = TarryMaterial.grass
	return _ground


static func map() -> GrowthMap:
	var map := GrowthMap.new(TarryLand.AREA, GRASS)
	for area in FLOWER_FIELDS:
		map.field(area, FLOWERS)
	for area in GRAIN_FIELDS:
		map.field(area, GRAIN)
	map.round_field(TownPlan.SQUARE, TownPlan.SQUARE_RADIUS + 6.0, SHORT)
	_clear_paving(map)
	_clear_houses(map)
	return map


static func _clear_paving(map: GrowthMap) -> void:
	for street in Terraces.UPPER_STREETS + Terraces.MIDDLE_STREETS:
		map.field(street.grow(-0.1), GrowthMap.BARE)
	map.round_field(Terraces.FOUNTAIN_PLACE, Terraces.FOUNTAIN_REACH, GrowthMap.BARE)
	map.round_field(TownPlan.SQUARE, TownPlan.SQUARE_RADIUS, GrowthMap.BARE)
	for edge: float in [TownPlan.UPPER_EDGE, TownPlan.MIDDLE_EDGE]:
		map.field(Rect2(TownPlan.MIDDLE_FIELD.position.x, edge - 0.6, TownPlan.MIDDLE_FIELD.size.x, Terraces.WALK + 0.7), GrowthMap.BARE)
		map.field(Rect2(-TownPlan.STREET - 1.0, edge - TownPlan.STAIR_RUN, TownPlan.STREET * 2.0 + 2.0, TownPlan.STAIR_RUN), GrowthMap.BARE)


static func _clear_houses(map: GrowthMap) -> void:
	for floor_area in FLOORS:
		map.field(floor_area, GrowthMap.BARE)
	TownHouses.each(func(house: Cottage, at: Vector3, degrees: float) -> void:
		var angle := deg_to_rad(degrees)
		map.turned_field(Vector2(at.x, at.z), Vector2(house.wide, house.deep) + Vector2.ONE * 0.5, angle, GrowthMap.BARE)
		map.turned_field(Vector2(at.x, at.z) + Vector2(0, -house.deep / 2.0 - 0.8).rotated(angle), Vector2(2.3, 1.8), angle, GrowthMap.BARE))
