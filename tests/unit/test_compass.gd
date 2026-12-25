extends TestCase

const E := Emblem.Id
const PLAYER := Faction.Id.PLAYER
const ENEMY := Faction.Id.ENEMY

var _changes: Array[RegimeChange] = []


func _new_compass() -> Compass:
	var compass := Compass.new(CompassTuning.new())
	compass.regime_changed.connect(func(change: RegimeChange) -> void: _changes.append(change))
	return compass


func test_emblem_rules_past_the_threshold() -> void:
	var compass := _new_compass()
	compass.push(E.FANG, 0.5, PLAYER)
	check_equal(compass.ruler, E.NONE, "not yet")
	compass.push(E.FANG, 0.1, PLAYER)
	check_equal(compass.ruler, E.FANG, "rules")
	check_equal(_changes[0].kind(), RegimeChange.Kind.FOUNDING, "founded from nothing")


func test_opposing_pushes_cancel() -> void:
	var compass := _new_compass()
	for i in 5:
		compass.push(E.FANG, 0.24, PLAYER)
		compass.push(E.VEIL, 0.24, ENEMY)
	check(compass.position.is_zero_approx(), "back at the centre")
	check_equal(compass.ruler, E.NONE, "nobody rules")


func test_marker_stays_inside_the_wheel() -> void:
	var compass := _new_compass()
	for i in 20:
		compass.push(E.CROWN, 0.24, PLAYER)
	check_near(compass.position.length(), 1.0, "clamped to the rim")


func test_drifts_back_and_regime_falls() -> void:
	var compass := _new_compass()
	compass.push(E.SWIFT, 0.6, PLAYER)
	compass.advance(60.0)
	check_equal(compass.ruler, E.NONE, "fell")
	check(compass.position.length() < 0.1, "near the centre")


func test_change_is_credited_to_the_main_contributor() -> void:
	var compass := _new_compass()
	compass.push(E.CROWN, 0.2, PLAYER)
	compass.push(E.CROWN, 0.4, ENEMY)
	check_equal(_changes[0].credited, ENEMY, "enemy did most of it")


func test_sliding_to_a_neighbour_is_a_succession() -> void:
	var compass := _new_compass()
	compass.push(E.CROWN, 0.8, PLAYER)
	for i in 4:
		compass.push(E.CRADLE, 0.24, PLAYER)
	check_equal(compass.ruler, E.CRADLE, "neighbour took over")
	check_equal(_changes.back().kind(), RegimeChange.Kind.SUCCESSION, "succession")


func test_crossing_the_centre_is_a_revolt() -> void:
	var compass := _new_compass()
	compass.push(E.CROWN, 0.6, PLAYER)
	for i in 6:
		compass.push(E.TORCH, 0.24, PLAYER)
		compass.advance(1.0)
	check_equal(compass.ruler, E.TORCH, "opposite rules")
	check_equal(_changes.back().previous, E.CROWN, "old ruler remembered")
	check_equal(_changes.back().kind(), RegimeChange.Kind.REVOLT, "revolt")


func test_a_long_interregnum_forgets_the_old_ruler() -> void:
	var compass := _new_compass()
	compass.push(E.CROWN, 0.6, PLAYER)
	compass.push(E.TORCH, 0.6, PLAYER)
	compass.advance(CompassTuning.new().interregnum_memory + 1.0)
	compass.push(E.TORCH, 0.7, PLAYER)
	check_equal(_changes.back().kind(), RegimeChange.Kind.FOUNDING, "starts afresh")


func test_clearing_forgets_everything() -> void:
	var compass := Compass.new(CompassTuning.new())
	var fallen := []
	compass.regime_fell.connect(func(previous: Emblem.Id) -> void: fallen.append(previous))
	compass.push(Emblem.Id.CROWN, 0.9, Faction.Id.PLAYER)
	compass.clear()
	check_equal(fallen, [Emblem.Id.CROWN], "the ruler falls")
	var changes := []
	compass.regime_changed.connect(func(change: RegimeChange) -> void: changes.append(change.previous))
	compass.push(Emblem.Id.TORCH, 0.9, Faction.Id.PLAYER)
	check_equal(changes, [Emblem.Id.NONE], "the next one founds, instead of revolting")
