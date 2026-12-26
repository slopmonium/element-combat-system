extends TestCase
## The enemies of one emblem at home on the Commons: what each does in peace, and what ends that.

const E := Emblem.Id

var _commons: PlaceFixture


func after_each() -> void:
	if _commons:
		_commons.close()


func _place() -> Commons:
	return _commons.game.place as Commons


## Waits so far from where one of this kind lives, on the way to the court, until all of them are out.
func _come_to(kind: StringName, away: float) -> Camp:
	_commons = await PlaceFixture.open(tree, "commons")
	var camp := _place().occupation.camp_of(kind)
	await _stand(camp, away)
	for step in 40:
		if camp.next_missing() == null:
			break
		await _commons.pass_time(0.1)
	check(camp.next_missing() == null, "all of them are out")
	check(camp.is_apart, "they live apart")
	return camp


func _stand(camp: Camp, away: float) -> void:
	var out := Emblem.direction(camp.emblem)
	var at := camp.middle - Vector3(out.x, 0, out.y) * away
	await _commons.put(CommonsStonework.on_ground(Vector2(at.x, at.z), 0.3))


func _actors(camp: Camp) -> Array[Actor]:
	var result: Array[Actor] = []
	for who in camp.left:
		result.append(who.brain.actor)
	return result


func _away(actor: Actor, from: Vector3) -> float:
	return CombatantRegistry.flat_distance(actor.global_position, from)


## Waits until something is so. Returns whether it ever was.
func _until(it_is_so: Callable, seconds: float) -> bool:
	for step in ceili(seconds / 0.1):
		if it_is_so.call():
			return true
		await _commons.pass_time(0.1)
	return it_is_so.call()


func _touch(actor: Actor) -> void:
	_commons.game.battle.hits.land(_commons.walker.combatant, actor.combatant, BattleFixture.touch(), _commons.walker.global_position)


func _is_roused(actor: Actor) -> bool:
	return not actor.combatant.calm


func test_the_heirs_quarrel_over_the_crown_until_somebody_comes() -> void:
	var camp := await _come_to(&"heir_sword", 15.0)
	var heirs := _actors(camp)
	var succession := _commons.game.succession
	check_equal(heirs.size(), 3, "three of them")
	var first := succession.crown.bearer
	check(await _until(func() -> bool: return succession.crown.place == Crown.Spot.ROLLING, 25.0), "one of them knocks it off another's head")
	check(await _until(func() -> bool: return succession.crown.place == Crown.Spot.WORN, 25.0), "and somebody puts it on again")
	check(first != null and heirs.all(func(heir: Actor) -> bool: return heir.combatant.calm and heir.combatant.health.ratio() == 1.0), "nobody is hurt, and nobody minds the walker")
	await _stand(camp, 6.0)
	check(await _until(func() -> bool: return heirs.all(_is_roused), 1.0), "all of them mind whoever comes among them")


func test_whoever_takes_the_crown_of_the_heirs_has_them_all_against_them() -> void:
	var camp := await _come_to(&"heir_sword", 15.0)
	var crown := _commons.game.succession.crown
	check(await _until(func() -> bool: return crown.place == Crown.Spot.LYING, 25.0), "it lies there")
	await _commons.put(crown.goal + Vector3.UP * 0.2)
	check(await _until(func() -> bool: return crown.place == Crown.Spot.STOLEN, 0.5), "somebody else has it")
	check(_actors(camp).all(_is_roused), "which nobody forgives")


func test_the_homestead_grazes_until_somebody_strikes_one_of_its_own() -> void:
	var camp := await _come_to(&"homestead", 6.0)
	var actors := _actors(camp)
	var beast := actors[0]
	check(await _until(func() -> bool: return beast.abilities.is_busy() and beast.abilities.current.ability.id == &"graze", 15.0), "it grazes")
	check(not actors.any(_is_roused), "and minds nobody")
	check(not actors[1].combatant.statuses.has(&"sheltered") and beast.find_children("*", "ShelterLook", true, false).is_empty(), "nobody needs shelter in peace")
	_touch(actors[1])
	await _commons.pass_time(0.5)
	check(actors.all(_is_roused), "all of them stand together")
	check(await _until(func() -> bool: return not beast.find_children("*", "ShelterLook", true, false).is_empty(), 6.0), "and it shelters them")


func test_the_stalker_follows_at_a_distance_until_its_prey_is_weak() -> void:
	var camp := await _come_to(&"stalker", 40.0)
	var cat := _actors(camp)[0]
	var walker := _commons.walker
	var close := func() -> bool: return _away(cat, walker.global_position) < 22.0
	check(await _until(close, 12.0), "it comes nearer: %.0f m" % _away(cat, walker.global_position))
	await _commons.pass_time(3.0)
	check(cat.combatant.calm and _away(cat, walker.global_position) > 11.0, "but not close")
	await _stand(camp, 12.0)
	await _commons.pass_time(4.0)
	check(cat.combatant.calm and _away(cat, walker.global_position) > 11.0, "it backs away: %.0f m" % _away(cat, walker.global_position))
	walker.combatant.health.take(walker.combatant.health.maximum * 0.6)
	check(await _until(_is_roused.bind(cat), 0.5), "until somebody is weak")
	check(await _until(func() -> bool: return _away(cat, walker.global_position) < 6.0, 8.0), "then it is there")


func test_the_rabble_dances_and_its_kegs_break_barricades() -> void:
	var camp := await _come_to(&"rabble", 24.0)
	check(await _until(func() -> bool: return _actors(camp).any(func(actor: Actor) -> bool: return actor.abilities.is_busy()), 3.0), "they dance")
	check(_actors(camp).all(func(actor: Actor) -> bool: return actor.combatant.calm), "for themselves")
	var piece: BarricadePiece = _place().find_children("*", "BarricadePiece", true, false)[0]
	var keg := (load("res://data/enemies/rabble.tres") as EnemyDefinition).keg.blast
	var thrower := _actors(camp)[0].combatant
	_commons.game.battle.detonate(thrower, keg, piece.global_position)
	check(piece.is_standing(), "one keg shakes it")
	_commons.game.battle.detonate(thrower, keg, piece.global_position)
	check(not piece.is_standing(), "two are too much")


func test_the_harriers_circle_over_their_nest() -> void:
	var camp := await _come_to(&"harrier", 26.0)
	check(camp.middle.distance_to(CommonsStonework.on_ground(CommonsPlan.spot(HarrierNest.LAND, HarrierNest.AT.x, HarrierNest.AT.y))) < 0.1, "they live where it is")
	var birds := _actors(camp)
	await _commons.pass_time(3.0)
	var before := birds.map(func(bird: Actor) -> Vector3: return bird.global_position)
	await _commons.pass_time(1.5)
	for index in birds.size():
		var out := _away(birds[index], camp.middle)
		check(out > 6.0 and out < 10.0, "it keeps to its circle: %.1f m" % out)
		check(birds[index].global_position.distance_to(before[index]) > 3.0, "and goes on")
	check(not birds.any(_is_roused), "nobody is near")
	await _stand(camp, 11.0)
	check(await _until(func() -> bool: return birds.all(_is_roused), 3.0), "all of them come at whoever is")


func test_a_harrier_of_the_nest_dives_right_after_it_soared_away() -> void:
	var camp := await _come_to(&"harrier", 26.0)
	var bird := _actors(camp)[0]
	for other in _actors(camp).slice(1): # so that nobody else has the turn
		other.combatant.health.take(99999.0)
	var begun: Array[StringName] = []
	bird.abilities.started.connect(func(use: AbilityUse) -> void: begun.append(use.ability.id))
	await _commons.put(bird.global_position + Vector3(0, 0.3, 2.5))
	for blow in 3:
		_touch(bird)
	check(await _until(func() -> bool: return begun == ([&"harrier_soar", &"harrier_dive"] as Array[StringName]), 2.1), "its circling does not keep it from that: %s" % [begun])


func test_two_rumours_hide_among_the_stones() -> void:
	var camp := await _come_to(&"rumour", 18.0)
	var rumours := _actors(camp)
	check_equal(rumours.size(), 2, "it has company")
	check(not rumours.any(_is_roused), "they drift about")
	await _stand(camp, 8.0)
	check(await _until(func() -> bool: return rumours.all(_is_roused), 1.0), "and both mind whoever comes")
	for rumour in rumours:
		_commons.game.battle.divide(rumour.combatant, (rumour.definition as EnemyDefinition).attacks[3].ability)
	await _commons.pass_time(0.2)
	check(rumours.all(func(rumour: Actor) -> bool: return Doubles.of(rumour).is_divided()), "there is room for more of both")
	check_equal(camp.left.size(), 2, "but only two live there")


func test_whoever_strikes_one_rumour_has_both() -> void:
	var camp := await _come_to(&"rumour", 25.0)
	var rumours := _actors(camp)
	_touch(rumours[0])
	check(await _until(func() -> bool: return rumours.all(_is_roused), 0.5), "the other one comes too")


func test_nobody_who_lives_apart_holds_a_land() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	for land in LandDefinition.all():
		var holding := land.camps.filter(func(camp: CampDefinition) -> bool: return not camp.is_apart)
		check_equal(_place().liberation.camps_left(land.emblem), holding.size(), land.title)
		for camp in land.camps:
			for member in camp.members:
				check(member.definition.emblem in [E.NONE, land.emblem], "%s is at home in %s" % [member.definition.display_name, land.title])


func test_the_rabble_is_whole_once_the_barricade_lies_behind() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	var mob := _place().occupation.camp_of(&"rabble")
	var barricade: Camp = _place().occupation.camps().filter(func(camp: Camp) -> bool: return camp.emblem == E.TORCH and not camp.is_apart)[0]
	var way := (mob.middle - barricade.middle).normalized()
	await _commons.put(CommonsStonework.on_ground(Vector2(barricade.middle.x, barricade.middle.z) + Vector2(way.x, way.z) * 21.0, 0.3))
	check(await _until(func() -> bool: return barricade.next_missing() == null, 4.0), "first those who are near")
	await _commons.put(CommonsStonework.on_ground(Vector2(mob.middle.x, mob.middle.z) - Vector2(way.x, way.z) * 22.0, 0.3))
	_commons.look(_commons.walker.global_position + Vector3.UP * 2.0, barricade.middle)
	await _commons.pass_time(2.0)
	check(barricade.count_out() > 0, "nobody vanishes who is looked at")
	_commons.look(_commons.walker.global_position + Vector3.UP * 2.0, mob.middle)
	check(await _until(func() -> bool: return mob.next_missing() == null, 3.0), "all of them are there, long before anyone reaches them")
	check(_place().warden.camps.reduce(func(sum: int, camp: Camp) -> int: return sum + camp.count_out(), 0) <= CampWarden.LIMIT, "and never too many")
