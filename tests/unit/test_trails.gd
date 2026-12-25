extends TestCase
## The ways through the lands, and the pool that they lead to.


func _trails() -> Array[Trail]:
	var result: Array[Trail] = []
	for land in LandDefinition.all():
		if land.emblem == PoolBed.LAND:
			result = land.trails
	return result


func test_the_water_is_knee_deep_and_ends_at_the_shore() -> void:
	var middle := Vector2(PoolBed.middle().x, PoolBed.middle().z)
	check(PoolBed.depth(middle) > 0.45 and PoolBed.depth(middle) < 0.7, "%.2f deep" % PoolBed.depth(middle))
	for step in 72:
		var angle := TAU * step / 72
		var way := Vector2.from_angle(angle)
		check(PoolBed.depth(middle + way * (PoolBed.shore(angle) - 2.0)) > 0.05, "water at %d" % (step * 5))
		check(PoolBed.LEVEL - HeightGrid.surface(middle + way * (PoolBed.shore(angle) + PoolWater.OVER)) < 0.0, "ends at %d" % (step * 5))


func test_every_way_leads_to_the_pool() -> void:
	for trail in _trails():
		var last := trail.points[-1]
		var beyond := PoolBed.beyond_shore(CommonsPlan.spot(PoolBed.LAND, last.x, last.y))
		check(trail.visit > 0 or beyond < 2.5, "%s ends %.1f m from the water" % [last, beyond])


func test_the_largest_prints_come_from_the_den() -> void:
	var from_den := _trails().filter(func(trail: Trail) -> bool: return trail.walker == Trail.Walker.BEAST and trail.points[0].distance_to(Den.AT) < 6.0)
	check_equal(from_den.size(), 1, "one way from the den")


## Nobody walks up a cliff.
func test_no_way_is_steep() -> void:
	for trail in _trails():
		var before := INF
		for point in trail.line():
			var high := HeightGrid.surface(CommonsPlan.spot(PoolBed.LAND, point.x, point.y))
			check(before == INF or absf(high - before) < 1.0, "%s climbs %.1f m at %s" % [trail.points[0], high - before, point])
			before = high


func test_steps_are_even() -> void:
	var trail := Trail.new()
	trail.points.assign([Vector2.ZERO, Vector2(10, 0)])
	var steps := trail.steps(2.0, 1.0)
	check_equal(steps.size(), 5, "steps")
	check(steps[2].origin.distance_to(Vector2(5, 0)) < 0.05, "the third at %s" % steps[2].origin)
	check(absf(trail.distance_to(Vector2(5, 3)) - 3.0) < 0.05, "distance")
