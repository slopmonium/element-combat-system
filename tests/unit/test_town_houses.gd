extends TestCase
## The ordinary houses of Tarry: each is built once, and what is too small for it throws no shadow.

var _houses: TownHouses


func after_each() -> void:
	if _houses:
		_houses.free()


func test_every_house_is_built_with_some_neighbours() -> void:
	var places: Array[Vector3] = []
	TownHouses.each(func(_house: Cottage, at: Vector3, _degrees: float) -> void: places.append(at))
	check_equal(places.size(), TownHouses.UPPER.size() + TownHouses.MIDDLE.size() + TownHouses.SQUARE.size(), "houses")
	for index in places.size():
		check_equal(places.find(places[index]), index, "nothing stands there twice")


func test_a_piece_stays_small_enough_to_be_left_out_of_view() -> void:
	_houses = TownHouses.new()
	_houses._ready()
	for body: Node3D in _houses.get_children():
		for shape: Node in body.get_children():
			if shape is GeometryInstance3D:
				var size := (shape as GeometryInstance3D).get_aabb().size
				check(maxf(size.x, size.z) < 40.0, "no wider than a few houses")


func test_trifles_are_only_seen() -> void:
	var m := Masonry.new()
	m.up_close(func() -> void: m.trim(Vector3.ONE, Color.WHITE, Vector3.ZERO))
	m.trim(Vector3.ONE, Color.WHITE, Vector3.ZERO)
	check_equal(m.trifles.indices.size(), m.part.indices.size(), "one box each")
	var built := Structure.seen("test_trifles", func(other: Masonry) -> void:
		other.up_close(func() -> void: other.trim(Vector3.ONE, Color.WHITE, Vector3.ZERO)), TarryMaterial.built())
	var shape := built.get_child(0) as GeometryInstance3D
	check_equal(shape.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "no shadow")
	check_near(shape.visibility_range_end, Structure.TRIFLES_REACH, "left out from afar")
	built.free()
