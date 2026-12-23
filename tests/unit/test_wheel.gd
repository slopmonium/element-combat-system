extends TestCase


func test_every_emblem_has_two_neighbours_two_apart_and_one_opposite() -> void:
	for emblem in Emblem.ALL:
		var counts := [0, 0, 0, 0]
		for other in Emblem.ALL:
			counts[Emblem.distance(emblem, other)] += 1
		check_equal(counts, [1, 2, 2, 1], "distances from %d" % emblem)


func test_agreed_opposites() -> void:
	check_equal(Emblem.opposite(Emblem.Id.CROWN), Emblem.Id.TORCH, "Crown")
	check_equal(Emblem.opposite(Emblem.Id.SWIFT), Emblem.Id.CRADLE, "Swift")
	check_equal(Emblem.opposite(Emblem.Id.VEIL), Emblem.Id.FANG, "Veil")


func test_opposites_cancel_on_the_wheel() -> void:
	for emblem in Emblem.ALL:
		var sum := Emblem.direction(emblem) + Emblem.direction(Emblem.opposite(emblem))
		check(sum.is_zero_approx(), "opposite of %d cancels it" % emblem)


func test_nearest_finds_the_sector() -> void:
	for emblem in Emblem.ALL:
		var off_centre := Emblem.direction(emblem).rotated(deg_to_rad(25.0)) * 0.4
		check_equal(Emblem.nearest(off_centre), emblem, "sector of %d" % emblem)
	check_equal(Emblem.nearest(Vector2.ZERO), Emblem.Id.NONE, "centre")
