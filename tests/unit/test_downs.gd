extends TestCase
## The rules of the Swift's Downs: when gusts come, the run, and the jumps beyond the rim.


func test_ribbons_rise_before_the_gust() -> void:
	var clock := GustClock.new()
	check(clock.raised() > 0.9, "sinking after the last one")
	clock.advance(GustClock.LULL)
	check_near(clock.raised(), 0.0, "still")
	clock.advance(GustClock.WARNING * 0.7)
	check(clock.raised() > 0.5 and not clock.is_blowing(), "a warning")
	check(clock.advance(GustClock.WARNING * 0.31), "begins")
	check(not clock.advance(0.1), "only once")
	check(clock.is_blowing(), "blows")


func test_a_gust_sets_down_at_its_end() -> void:
	var lane := GustLane.new(Vector3.ZERO, Vector3(12, 3, 0))
	check(lane.holds(Vector3(1, 2, 1)), "at its start")
	check(not lane.holds(Vector3(5, 2, 6)), "not beside it")
	check_near(lane.push(Vector3(2, 2, 0)).x, GustLane.FASTEST, "onward")
	check(lane.push(Vector3(13, 2, 0)).x < 0.0, "not past its end")
	check(lane.push(Vector3(6, 2, 1)).z < 0.0 and lane.push(Vector3(6, 2, -1)).z > 0.0, "back to the middle")


func test_a_run_that_is_faster_than_the_gust() -> void:
	var race := RibbonRace.new()
	var seen := {"passed": 0, "times": [], "lost": 0}
	race.passed.connect(func(_gate: int) -> void: seen.passed += 1)
	race.finished.connect(func(seconds: float) -> void: seen.times.append(seconds))
	race.lost.connect(func() -> void: seen.lost += 1)
	_run(race, 9.0)
	check_equal(seen.passed, RibbonCourse.GATES.size() - 1, "pairs")
	check_near(race.best, RibbonCourse.length() / 9.0, "time", 0.2)
	_run(race, 8.0)
	check_equal(seen.times.size(), 2, "both arrived")
	check_near(race.best, seen.times[0], "the better one stays")
	_run(race, 5.0)
	check_equal(seen.lost, 1, "too slow")
	check_equal(seen.times.size(), 2, "and no time")
	check(not race.is_on(), "over")


func test_only_the_right_way_through_a_pair_counts() -> void:
	var gate := RibbonCourse.gate(0)
	var way := RibbonCourse.ahead(0)
	check(RibbonCourse.leads_through(0, gate - way, gate + way), "forward")
	check(not RibbonCourse.leads_through(0, gate + way, gate - way), "back")
	var beside := way.orthogonal() * (RibbonCourse.WIDE / 2.0 + 0.3)
	check(not RibbonCourse.leads_through(0, gate - way + beside, gate + way + beside), "beside")


func test_the_team_can_outrun_the_gust() -> void:
	var needed := RibbonCourse.length() / ((RibbonCourse.length() + RibbonCourse.HEAD_START) / RibbonCourse.SPEED)
	for path in DirAccess.get_files_at("res://data/characters"):
		var definition := load("res://data/characters/" + path) as ActorDefinition
		check(definition.move_speed * PlayerController.SPRINT_PACE > needed * 1.06, "%s is fast enough" % path)
		check(definition.move_speed < needed, "%s has to run" % path)


func test_every_leap_is_longer_than_the_one_before() -> void:
	for index in range(2, LeapStones.STONES.size()):
		check(LeapStones.gap(index) > LeapStones.gap(index - 1), "stone %d: %.1f m" % [index, LeapStones.gap(index)])


func test_the_road_is_one_ring() -> void:
	check_near(RingRoad.between(1.0, RingRoad.LONG - 1.0), -2.0, "back over the start")
	check_near(RingRoad.along(Vector2.RIGHT.rotated(1.0) * 50.0), CommonsPlan.RING, "along")
	var here := RingRoad.place(50.0)
	var next := RingRoad.place(51.0)
	check(-here.basis.z.dot(next.origin - here.origin) > 0.95, "ahead is ahead")
	check(here.basis.y.y > 0.98, "upright")
	check(absf(here.basis.determinant() - 1.0) < 0.001, "not mirrored")


func test_times_are_written_down() -> void:
	check_equal(RibbonRun.written(12.38), "12.3", "to a tenth")
	check(not BrushWriting.paint("10.4", 0.4, Color.BLACK).indices.is_empty(), "painted")


## Somebody runs along the course this fast, until they arrive or are caught.
func _run(race: RibbonRace, speed: float) -> void:
	var along := -2.0
	while along < RibbonCourse.length() + 1.0 and (along < 1.0 or race.is_on()):
		race.advance(RibbonCourse.place(along), 1.0 / 60.0)
		along += speed / 60.0
