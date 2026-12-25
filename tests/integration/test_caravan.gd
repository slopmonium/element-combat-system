extends TestCase
## The caravan on the ring road: it rolls, it flees, and it can be stopped.

const E := Emblem.Id

var _commons: PlaceFixture


func after_each() -> void:
	if _commons:
		_commons.close()


## With the walker right behind the caravan's second wagon.
func _meet(notice := true) -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	if not notice:
		for who in _camp().left:
			who.definition.notice_range = 0.1
	await _keep_beside(1, 6.0, 1.5)


func _place() -> Commons:
	return _commons.game.place as Commons


func _camp() -> Camp:
	return _place().occupation.camps().filter(func(camp: Camp) -> bool: return not camp.wagons.is_empty())[0]


func _wagons() -> Array[CaravanWagon]:
	return _place().occupation.caravan().wagons()


## Carries the walker along, this far outside of a wagon.
func _keep_beside(number: int, aside: float, seconds: float) -> void:
	for step in ceili(seconds / 0.1):
		var at := _wagons()[number].global_transform * Vector3(aside, 0, 0)
		await _commons.put(CommonsStonework.on_ground(Vector2(at.x, at.z), 0.3))


func _break_wheel(wagon: CaravanWagon) -> void:
	var hit := HitDefinition.new()
	hit.poise_damage = 1000.0
	wagon._wheels[1].body.take(hit)


func _between(value: float, least: float, most: float, what: String) -> void:
	check(value >= least and value <= most, "%s: %.2f is not between %.2f and %.2f" % [what, value, least, most])


func test_they_ride_and_walk_along() -> void:
	await _meet(false)
	check_equal(_camp().count_out(), 6, "all are out")
	var before := _wagons()[0].along
	await _keep_beside(1, 6.0, 8.0)
	var rolled := RingRoad.between(before, _wagons()[0].along)
	_between(rolled, Caravan.ROLL * 7.0, Caravan.ROLL * 9.5, "metres")
	for index in 6:
		var who := _camp().left[index]
		var away := who.at.distance_to(who.brain.actor.global_position)
		check(away < 1.3, "number %d is %.1f m from their place" % [index, away])
	for number in 2:
		_between(RingRoad.between(_wagons()[number + 1].along, _wagons()[number].along), Caravan.APART - 1.6, Caravan.APART + 1.6, "gap")


func test_they_flee_and_fight_and_stop_one_by_one() -> void:
	await _meet()
	await _keep_beside(1, 3.4, 3.0)
	check(not _camp().is_calm(), "they mind")
	_between(_wagons()[0].speed, Caravan.RUSH * 0.9, Caravan.RUSH * Caravan.CATCHING_UP, "fast")
	var middle := _wagons()[1]
	_break_wheel(middle)
	await _keep_beside(1, 3.4, 1.5)
	check_equal(middle.speed, 0.0, "stopped")
	check(_wagons()[0].speed > 0.0 and _wagons()[2].speed > 0.0, "the others go on")
	var stopped := middle.along
	await _keep_beside(2, 3.4, 8.0)
	check(is_equal_approx(middle.along, stopped), "stays")
	check(RingRoad.between(stopped, _wagons()[2].along) > 4.0, "the last one got past it")
	for wagon in _wagons():
		_break_wheel(wagon)
	await _keep_beside(2, 3.4, 1.5)
	for who in _camp().left:
		check(who.brain == null or who.brain.territory.berth == null and not who.definition.stays, "on foot")


func test_without_anybody_left_it_is_over() -> void:
	await _meet()
	for who: Inhabitant in _camp().left.duplicate():
		who.brain.actor.combatant.health.take(99999.0)
	await _commons.pass_time(2.5)
	check(_wagons().all(func(wagon: CaravanWagon) -> bool: return wagon.speed == 0.0), "stand still")
	check(_place().liberation.is_free(E.SWIFT), "free")


func test_what_is_broken_is_mended_once_nobody_is_near() -> void:
	await _meet()
	_break_wheel(_wagons()[0])
	await _commons.pass_time(0.5)
	check(not _wagons()[0].is_rolling(), "broken")
	var away := -_wagons()[0].global_position
	await _commons.put(CommonsStonework.on_ground(Vector2(away.x, away.z), 0.3))
	await _commons.pass_time(1.0)
	check(_wagons()[0].is_rolling(), "rolls again")


func test_one_can_ride_along() -> void:
	await _meet(false)
	var wagon := _wagons()[1]
	_commons.walker.motor.stop()
	_commons.walker.global_position = wagon.global_transform * Vector3(0, CaravanWagon.DECK + CaravanWagon.ROOF, 1.0)
	await _commons.pass_time(4.0)
	var local := wagon.global_transform.affine_inverse() * _commons.walker.global_position
	check(local.distance_to(Vector3(0, CaravanWagon.DECK + CaravanWagon.ROOF - 0.15, 1.0)) < 0.7, "still up there, at %s" % local)


func test_nothing_stands_in_its_way() -> void:
	await _meet(false)
	var space := _commons.walker.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(CaravanWagon.WIDE + 1.0, 3.0, CaravanWagon.LONG)
	query.shape = box
	query.collision_mask = Ground.SOLID
	query.exclude = _wagons().map(func(wagon: CaravanWagon) -> RID: return wagon.get_rid())
	for swerve: float in [0.0, Caravan.SWERVE]:
		for along in range(0, floori(RingRoad.LONG), 2):
			query.transform = RingRoad.place(along, swerve).translated_local(Vector3(0, 2.4, 0))
			var found := space.intersect_shape(query, 1)
			check(found.is_empty(), "%s stands %d m along the road" % [found[0].collider.name if found else "", along])


func test_whoever_falls_off_climbs_back() -> void:
	await _meet(false)
	var rider := _camp().left[0]
	var body := rider.brain.actor
	var beside := _wagons()[0].global_transform * Vector3(3.0, 0, 1.0)
	body.motor.stop()
	body.global_position = CommonsStonework.on_ground(Vector2(beside.x, beside.z), 0.2)
	await _commons.pass_time(4.0)
	check(body.global_position.distance_to(rider.at) < 1.0, "%.1f m from their place" % body.global_position.distance_to(rider.at))


func test_the_drums_do_not_call_it() -> void:
	await _meet(false)
	_place().warden.raise_alarm(_wagons()[0].global_position)
	await _keep_beside(1, 6.0, 1.0)
	check(_camp().left.all(func(who: Inhabitant) -> bool: return not who.brain.territory.is_called), "they roll on")


func test_it_makes_room_for_a_camp_that_is_nearer() -> void:
	var camp := CampDefinition.new()
	for index in 6:
		var member := CampMember.new()
		member.definition = load("res://data/enemies/grunt.tres")
		camp.members.append(member)
	camp.at = Vector2(0, 100)
	var near := Camp.new(E.SWIFT, camp)
	camp.at = Vector2(0, 69)
	var caravan := Camp.new(E.SWIFT, camp)
	var wagon := Node3D.new()
	tree.root.add_child(wagon)
	wagon.global_position = caravan.middle
	caravan.wagons = [wagon]
	var warden := CampWarden.new()
	warden.camps = [caravan, near]
	var brains: Array[EnemyBrain] = []
	warden.called_up.connect(func(who: Inhabitant) -> void:
		who.brain = EnemyBrain.new()
		who.brain.actor = _commons_free_actor()
		brains.append(who.brain))
	warden.sent_home.connect(func(who: Inhabitant) -> void: who.brain = null)
	for step in 8:
		warden.look_from(caravan.middle)
	check_equal(caravan.count_out(), 6, "the caravan is out")
	for step in 8:
		warden.look_from(near.middle)
	check_equal(near.count_out(), 6, "all of the camp")
	check(caravan.count_out() <= 2, "and the caravan has made room")
	warden.free()
	wagon.free()
	for brain in brains:
		brain.actor.free()
		brain.free()


## Somebody who minds nobody.
func _commons_free_actor() -> Actor:
	var actor := Actor.new()
	actor.combatant = Combatant.new()
	actor.combatant.calm = true
	actor.add_child(actor.combatant)
	return actor
