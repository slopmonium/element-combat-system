extends TestCase
## The Rumour: it hides among false copies of itself, and only its shadow tells which one is true.

const RUMOUR := "rumour"

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null


func _ability(id: StringName) -> AbilityDefinition:
	return (load("res://data/enemies/rumour.tres") as EnemyDefinition).abilities().filter(func(ability: AbilityDefinition) -> bool: return ability.id == id)[0]


func _others(rumour: Actor) -> Array[Actor]:
	var result: Array[Actor] = []
	for combatant in _fixture.battle.registry.all():
		if combatant.faction == Faction.Id.ENEMY and combatant != rumour.combatant:
			result.append(combatant.body as Actor)
	return result


## One that has just divided in front of somebody who cannot be hurt.
func _divided() -> Array[Actor]:
	_fixture = BattleFixture.create(tree)
	var rumour := _fixture.add_minded(RUMOUR, Emblem.Id.VEIL, Vector3(0, 0, -4))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	hero.protected = true
	await _fixture.pass_time(0.1)
	rumour.use(_ability(&"rumour_hearsay"), Vector3.BACK)
	await _fixture.pass_time(1.5)
	return [rumour, hero]


func _strike(victim: Actor, by: Actor) -> HitReport:
	return _fixture.battle.hits.land(by.combatant, victim.combatant, BattleFixture.touch(), by.global_position)


func test_it_divides_into_three_that_look_alike() -> void:
	var both: Array = await _divided()
	var rumour: Actor = both[0]
	var others := _others(rumour)
	check_equal(others.size(), 2, "two false ones")
	for other in others:
		check(other.combatant.hollow, "nobody is there")
		check_equal(other.definition.id, rumour.definition.id, "it looks like the true one")
		check_near(other.combatant.health.ratio(), rumour.combatant.health.ratio(), "and as healthy")
		check(CombatantRegistry.flat_distance(other.global_position, rumour.global_position) > 2.0, "each has a place of its own")
		check_near(CombatantRegistry.flat_distance(other.global_position, both[1].global_position), 5.5, "around its foe", 0.6)


func test_the_true_one_is_not_always_in_the_same_place() -> void:
	var sides: Dictionary[int, bool] = {}
	for attempt in 12:
		var both: Array = await _divided()
		sides[signi(roundi((both[0] as Actor).global_position.x))] = true
		after_each()
	check(sides.size() > 1, "one cannot learn where it goes")


func test_all_of_them_attack_soon_and_in_any_order() -> void:
	var firsts: Dictionary[bool, bool] = {}
	for attempt in 30:
		if firsts.size() == 2:
			break
		_fixture = BattleFixture.create(tree)
		var rumour := _fixture.add_minded(RUMOUR, Emblem.Id.VEIL, Vector3(0, 0, -4))
		_fixture.add_character("oma", Vector3.ZERO).protected = true
		var begun: Array[Actor] = []
		await _fixture.pass_time(0.1)
		rumour.use(_ability(&"rumour_hearsay"), Vector3.BACK)
		await _fixture.pass_time(1.45)
		var everyone := _others(rumour)
		everyone.append(rumour)
		for one in everyone:
			one.abilities.started.connect(func(_use: AbilityUse) -> void: if not one in begun: begun.append(one))
		await _fixture.pass_time(5.5) # some have to come closer first, around the others
		check_equal(begun.size(), 3, "every one of them attacks")
		firsts[begun[0] == rumour] = true
		_fixture.free()
		_fixture = null
	check_equal(firsts.size(), 2, "sometimes the true one is first, and sometimes a false one")


func test_only_the_true_one_throws_a_shadow() -> void:
	var both: Array = await _divided()
	var rumour: Actor = both[0]
	check(_shadows(rumour) > 0, "the true one does")
	for other in _others(rumour):
		check_equal(_shadows(other), 0, "a false one does not")


func _shadows(actor: Actor) -> int:
	return ActorVisual.of(actor).find_children("*", "MeshInstance3D", true, false).filter(func(shape: MeshInstance3D) -> bool:
		return shape.visible and shape.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF).size()


func test_a_false_one_clouds_the_mind_and_is_gone() -> void:
	var both: Array = await _divided()
	var rumour: Actor = both[0]
	var hero: Actor = both[1]
	var false_one := _others(rumour)[0]
	check(_strike(false_one, hero) == null, "nothing is hit")
	check(hero.combatant.statuses.has(&"clouded"), "whoever strikes it is deceived")
	check(not false_one.visible and _others(rumour).size() == 1, "and it is gone, the other is not")
	check(not rumour.is_helpless(), "the true one does not mind")


func test_the_true_one_reels_and_the_others_go() -> void:
	var both: Array = await _divided()
	var rumour: Actor = both[0]
	var hero: Actor = both[1]
	_strike(rumour, hero)
	check(rumour.is_helpless(), "it is found out")
	check(_others(rumour).is_empty(), "nobody believes the others any more")
	check(not hero.combatant.statuses.has(&"clouded"), "and nobody is deceived")


func test_a_parry_sees_through_a_false_one() -> void:
	var both: Array = await _divided()
	var rumour: Actor = both[0]
	_others(rumour)[0].stagger()
	check_equal(_others(rumour).size(), 1, "it is gone")
	check(not (both[1] as Actor).combatant.statuses.has(&"clouded"), "without deceiving anybody")


func test_pain_that_spreads_passes_through_false_ones() -> void:
	var both: Array = await _divided()
	var false_one := _others(both[0])[0]
	check(_fixture.battle.dealer.deal(both[1].combatant, false_one.combatant, 50.0, HitReport.Kind.REACTION) == null, "nobody is there to hurt")
	check(false_one.visible, "and it does not give the false one away")


func test_wolves_neither_give_away_a_false_one_nor_deceive_who_called_them() -> void:
	var both: Array = await _divided()
	var hero: Actor = both[1]
	var false_one := _others(both[0])[0]
	var report := _fixture.battle.hits.land(hero.combatant, false_one.combatant, BattleFixture.touch(), hero.global_position, HitReport.Kind.PACK)
	check(report == null, "nobody is there to bite")
	check(false_one.combatant.on_field, "it stays")
	check_equal(hero.combatant.statuses.active().size(), 0, "nobody is deceived")


func test_false_ones_go_by_themselves_and_with_the_true_one() -> void:
	var both: Array = await _divided()
	var rumour: Actor = both[0]
	Doubles.of(rumour)._left = 0.05
	await _fixture.pass_time(0.2)
	check(_others(rumour).is_empty(), "after a while")
	after_each()
	both = await _divided()
	rumour = both[0]
	rumour.combatant.health.take(99999.0)
	check(_others(rumour).is_empty(), "when it falls")


func test_a_false_one_strikes_softly_and_never_divides() -> void:
	var truth: EnemyDefinition = load("res://data/enemies/rumour.tres")
	var hearsay := _ability(&"rumour_hearsay")
	var falsehood := truth.doubles.falsehood_of(truth, hearsay)
	check(falsehood.power < truth.power * 0.5, "it hurts less")
	check(not hearsay in falsehood.abilities(), "a rumour of a rumour would never end")
	check(truth.power > falsehood.power and hearsay in truth.abilities() and not truth.hollow, "the true one stays as it was")


func test_it_divides_when_pressed() -> void:
	_fixture = BattleFixture.create(tree)
	var rumour := _fixture.add_minded(RUMOUR, Emblem.Id.VEIL, Vector3(0, 0, -2))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	hero.protected = true
	await _fixture.pass_time(0.1)
	for blow in 5:
		_strike(rumour, hero)
	await _fixture.pass_time(0.3)
	check(rumour.abilities.is_busy() and rumour.abilities.current.ability.id == &"rumour_hearsay", "it begins to talk")
	await _fixture.pass_time(1.5)
	check_equal(_others(rumour).size(), 2, "and hides among the others")
