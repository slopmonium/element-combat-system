extends TestCase


func test_every_point_of_a_sheet_is_held_completely() -> void:
	var round := SwaySheet.new(&"skirt", &"hips", [0.0, 90.0, 180.0, 270.0], [[0.0, 0.1, 0.1, 0.0], [-0.3, 0.2, 0.2, 0.0], [-0.6, 0.3, 0.3, 0.0]])
	round.closed = true
	for sheet: SwaySheet in [round, FlatSheet.new(&"cloth", &"bar", 2.0, 4.0, 4, 5)]:
		for x in range(-6, 7):
			for y in range(-20, 3):
				var shares := sheet.weigh(Vector3(x * 0.2, y * 0.2, 0.05))
				var sum := 0.0
				for joint: StringName in shares:
					sum += shares[joint]
				check_near(sum, 1.0, "shares at %d, %d of %s" % [x, y, sheet.title])
				check(shares.size() <= 4, "no more than a mesh can hold")


func test_a_sheet_follows_its_nearest_joint() -> void:
	var sheet := FlatSheet.new(&"cloth", &"bar", 2.0, 4.0, 5, 4)
	check_near(sheet.weigh(Vector3(0, -2.5, 0))[&"cloth_2_2"], 1.0, "middle of the third row")
	check(sheet.weigh(Vector3(0, 0.6, 0)).has(&"bar"), "the top is fixed")


func test_a_blast_pushes_the_air_away_and_passes() -> void:
	var place := Vector3(3, 0, 0)
	Wind.blast(Vector3.ZERO, 1.0)
	Wind.advance(0.15)
	var calm := Wind.TOWARD * Wind.gust(place, Wind.now())
	check((Wind.at(place) - calm).x > 1.0, "pushed away")
	Wind.advance(2.0)
	check(Wind.at(place).is_equal_approx(Wind.TOWARD * Wind.gust(place, Wind.now())), "only the breeze is left")


func test_a_shove_moves_the_view_and_comes_to_rest() -> void:
	var shake := CameraShake.new()
	shake.shove(Vector3(0, 0, -2), 1.0)
	shake.advance(0.03)
	check(shake.offset.z < -0.03, "goes with the blow")
	for frame in 120:
		shake.advance(1.0 / 60.0)
	check(shake.offset.length() < 0.001, "settles")


func test_what_hovers_stays_near_its_place() -> void:
	var rock := Node3D.new()
	rock.position = Vector3(5, 10, 0)
	rock.add_child(Hover.new(2.0, 8.0, 5.0))
	tree.root.add_child(rock)
	var heights: PackedFloat32Array = []
	for frame in 600:
		await tree.process_frame
		heights.append(rock.position.y)
	heights.sort()
	check(heights[0] >= 8.7 and heights[-1] <= 11.3, "within its reach")
	check(heights[-1] - heights[0] > 1.0, "but moving")
	check_near(rock.position.x, 5.0, "only up and down")
	rock.free()
