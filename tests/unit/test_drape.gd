extends TestCase
## Cloth that is simulated: it hangs, keeps its size and lies on what is beneath it.

const PICTURE := 1.0 / 60.0
const COLUMNS := 8
const ROWS := 4
const LONG := 0.2 ## metres between two rows


func test_cloth_hangs_down_and_keeps_its_length() -> void:
	var fabric := _loose()
	var shape := _tube(0.15)
	var weave := Weave.new(fabric, shape, COLUMNS, true)
	for point in weave.points.size():
		weave.points[point] += Vector3(0.1, 0.05, 0.0) * (point % ROWS)
	_let_fall(weave, shape, [])
	for column in COLUMNS:
		for row in range(1, ROWS):
			var way := weave.points[column * ROWS + row] - weave.points[column * ROWS + row - 1]
			check_near(way.length(), LONG, "as long as it was", 0.002)
			check(way.normalized().y < -0.95, "it hangs, not %.2f" % way.normalized().y)


func test_cloth_lies_on_a_raised_leg() -> void:
	var shape := _tube(0.15)
	var weave := Weave.new(_loose(), shape, COLUMNS, true)
	var leg := LimbLayer.new(0.08, 0.07, 0.6, 0.05)
	var knee := Vector3(0, -0.15, 0.4)
	leg.move(Vector3.ZERO, knee, _outward(), Vector3.UP)
	_let_fall(weave, shape, [leg])
	var front := 0 # its way out is +Z
	check(weave.points[front + 2].z > 0.3, "the front is at %.2f m, over the knee" % weave.points[front + 2].z)
	for point in weave.points.size():
		if point % ROWS:
			check(leg.way_out(weave.points[point], point / ROWS, 0.0).length() < 0.02, "point %d is outside of the leg" % point)


func test_cloth_comes_to_rest() -> void:
	var shape := _tube(0.15)
	var weave := Weave.new(_loose(), shape, COLUMNS, true)
	var leg := LimbLayer.new(0.08, 0.07, 0.6, 0.05)
	leg.move(Vector3.ZERO, Vector3(0, -0.3, 0.3), _outward(), Vector3.UP)
	_let_fall(weave, shape, [leg])
	var before := weave.points.duplicate()
	weave.step(PICTURE, shape, Transform3D.IDENTITY, Vector3.DOWN * 9.8, Vector3.UP, [leg])
	for point in before.size():
		check(before[point].distance_to(weave.points[point]) < 0.004, "point %d still moves" % point)


func test_a_limb_pushes_cloth_only_to_its_own_side() -> void:
	var limb := LimbLayer.new(0.1, 0.1, 0.6, 0.0)
	limb.move(Vector3(0, 1, 0), Vector3.ZERO, [Vector3.BACK, Vector3.FORWARD], Vector3.UP)
	var place := Vector3(0, 0.5, 0.02)
	check(limb.way_out(place, 0, 0.0).is_equal_approx(Vector3(0, 0, 0.08)), "the front one goes to the front")
	check(limb.way_out(place, 1, 0.0).is_equal_approx(Vector3(0, 0, -0.12)), "the back one goes to the back, though it is further")
	check(limb.way_out(Vector3(0, 0.5, 0.2), 0, 0.0) == Vector3.ZERO, "outside nothing happens")


func test_what_hangs_down_the_back_stays_there() -> void:
	var back := BackLayer.new()
	back.move(Transform3D(Basis.IDENTITY, Vector3(0, 1.4, 0)), [Vector3.FORWARD, Vector3.BACK])
	check(back.way_out(Vector3(0, 1.2, 0.1), 0, 0.02).is_equal_approx(Vector3(0, 0, -0.12)), "hair from the back returns to it")
	check(back.way_out(Vector3(0, 1.2, 0.1), 1, 0.02) == Vector3.ZERO, "a lock at the front stays in front")
	check(back.way_out(Vector3(0, 0.9, 0.1), 0, 0.02) == Vector3.ZERO, "below the back it falls freely")
	check(back.way_out(Vector3(0, 1.6, 0.1), 0, 0.02) == Vector3.ZERO, "over the shoulders nothing holds it")


func test_one_cloth_lies_over_another() -> void:
	var under := Weave.new(_loose(), _tube(0.15), COLUMNS, true)
	var layer := WeaveLayer.new(under, Transform3D.IDENTITY)
	var out := layer.way_out(Vector3(0, -0.3, 0.12), 0, 0.02)
	check(out.is_equal_approx(Vector3(0, 0, 0.05)), "it comes out by %s" % out)
	check(layer.way_out(Vector3(0, -0.9, 0.12), 0, 0.02) == Vector3.ZERO, "below the hem there is nothing to lie on")


func test_beyond_its_edge_a_layer_never_pushes() -> void:
	var limb := LimbLayer.new(0.1, 0.06, 0.6, 0.07)
	limb.move(Vector3(0.1, 0.9, 0), Vector3(0.2, 0.5, 0.3), _outward(), Vector3.UP)
	var back := BackLayer.new()
	back.move(Transform3D(Basis(Vector3.RIGHT, 0.4), Vector3(0, 1.4, 0)), _outward())
	var chance := RandomNumberGenerator.new()
	chance.seed = 5
	for layer: DrapeLayer in [limb, back]:
		var pushed := 0
		var beyond := 0
		for step in 4000:
			var place := Vector3(chance.randf_range(-0.5, 0.5), chance.randf_range(0.2, 1.5), chance.randf_range(-0.5, 0.5))
			var column := step % COLUMNS
			var is_pushed := layer.way_out(place, column, 0.02) != Vector3.ZERO
			var is_beyond := layer.edge(column, 0.02).is_point_over(place)
			pushed += int(is_pushed)
			beyond += int(is_beyond)
			if is_pushed and is_beyond:
				check(false, "%s pushes %s, which is beyond its edge" % [layer.get_script().get_global_name(), place])
				return
		check(pushed > 100 and beyond > 1000, "both happen: %d and %d times" % [pushed, beyond])


func test_a_cape_opens_like_two_wings() -> void:
	var shape: PackedVector3Array = [] # two columns for each half, seen from behind
	for side: float in [-1.0, 1.0]:
		for beside: float in [0.05, 0.2]:
			for row in ROWS:
				shape.append(Vector3(side * beside, -LONG * row, 0.1))
	var open := WingSpread.new().opened(shape, 4)
	for column in 4:
		var top := column * ROWS
		check(open[top] == shape[top], "it stays pinned to the shoulders")
		var hem := top + ROWS - 1
		check(open[hem].x * shape[hem].x > 0.0 and absf(open[hem].x) > absf(shape[hem].x) + 0.2, "column %d goes to its own side" % column)
		for row in range(1, ROWS):
			check_near(open[top + row].distance_to(open[top + row - 1]), LONG, "nothing stretches", 0.001)
	check(open[2 * ROWS - 1].y > open[ROWS - 1].y, "the outer feathers point up further than the inner ones")


func _loose() -> DrapeFabric:
	var fabric := DrapeFabric.new()
	fabric.hold_top = 0.0
	fabric.hold_hem = 0.0
	fabric.widest = 3.0
	fabric.closest = 0.0
	fabric.sewn = 0.0
	return fabric


func _let_fall(weave: Weave, shape: PackedVector3Array, layers: Array[DrapeLayer]) -> void:
	weave.sides = Array(_outward()).map(func(out: Vector3) -> Vector3: return out.cross(Vector3.UP))
	for picture in 240:
		weave.step(PICTURE, shape, Transform3D.IDENTITY, Vector3.DOWN * 9.8, Vector3.UP, layers)


func _outward() -> PackedVector3Array:
	var result: PackedVector3Array = []
	for column in COLUMNS:
		result.append(Vector3.BACK.rotated(Vector3.UP, TAU * column / COLUMNS))
	return result


func _tube(wide: float) -> PackedVector3Array:
	var result: PackedVector3Array = []
	for out in _outward():
		for row in ROWS:
			result.append(out * wide + Vector3.DOWN * LONG * row)
	return result
