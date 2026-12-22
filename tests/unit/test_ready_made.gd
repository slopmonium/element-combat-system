extends TestCase


func test_what_is_not_packed_gets_built() -> void:
	var made := ReadyMade.take("nothing_by_this_name", func() -> Resource: return BoxMesh.new())
	check(made is BoxMesh, "built on the spot")


func test_a_figure_is_named_after_what_it_looks_like() -> void:
	var titles: PackedStringArray = []
	for look in Cast.figures():
		check(look.fingerprint() == look.fingerprint(), "always the same")
		check(look.fingerprint() not in titles, "different for everyone")
		titles.append(look.fingerprint())


func test_a_crowd_keeps_places_and_tints() -> void:
	var crowd := Crowd.new(BoxMesh.new(), true)
	var place := Transform3D(Basis(Vector3.UP, 0.7).scaled(Vector3.ONE * 1.5), Vector3(1, 2, 3))
	crowd.add(place, Color(0.1, 0.2, 0.3, 0.4), Color.RED)
	var numbers := crowd.gather().buffer
	check_equal(numbers.size(), 20, "place, tint and data")
	check_near(numbers[3], 1.0, "x")
	check_near(numbers[7], 2.0, "y")
	check_near(numbers[11], 3.0, "z")
	check_near(numbers[2], place.basis.z.x, "turned")
	check_near(numbers[12], 1.0, "tint")
	check_near(numbers[19], 0.4, "data")
