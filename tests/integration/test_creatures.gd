extends TestCase
## Creatures keep to their homes, mind who comes near, and can be fought.

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()


func _creature(id: String, at: Vector3) -> Actor:
	if _fixture == null:
		_fixture = BattleFixture.create(tree)
	return _fixture.add_creature(id, at)


func _brain(of: Actor) -> EnemyBrain:
	return of.get_node(^"Brain")


func test_they_leave_everyone_alone_who_keeps_away() -> void:
	var creature := _creature("lampwing", Vector3.ZERO)
	_fixture.add_character("rusk", Vector3(0, 0, 14))
	await _fixture.pass_time(5.0)
	check(creature.combatant.calm, "calm")
	check(creature.global_position.length() < 6.0, "stays around its home")


func test_they_mind_whoever_comes_near_until_it_goes() -> void:
	var creature := _creature("tenant", Vector3.ZERO)
	var visitor := _fixture.add_character("rusk", Vector3(0, 0, 3))
	await _fixture.pass_time(0.2)
	check(not creature.combatant.calm, "roused")
	visitor.global_position = Vector3(0, 0, 30)
	await _fixture.pass_time(0.2)
	check(creature.combatant.calm, "calm again")


func test_a_blow_from_afar_rouses_them() -> void:
	var creature := _creature("lampwing", Vector3.ZERO)
	var visitor := _fixture.add_character("rusk", Vector3(0, 0, 9))
	await _fixture.pass_time(0.1)
	_fixture.battle.hits.land(visitor.combatant, creature.combatant, BattleFixture.touch(), Vector3.ZERO)
	await _fixture.pass_time(0.1)
	check(not creature.combatant.calm, "roused")


func test_every_attack_of_theirs_lands() -> void:
	for id: String in ["lampwing", "tenant"]:
		var creature := _creature(id, Vector3.ZERO)
		_brain(creature).set_physics_process(false)
		for attack in (creature.definition as EnemyDefinition).attacks:
			creature.global_position = Vector3.ZERO
			var victim := _fixture.add_character("rusk", Vector3(0, 0, -maxf(attack.minimum_distance + 0.5, attack.maximum_distance - 0.6)))
			await _fixture.pass_time(0.1)
			creature.use(attack.ability, Vector3.FORWARD, victim.combatant)
			await _fixture.pass_time(attack.ability.duration + 0.2)
			check(victim.combatant.health.ratio() < 1.0, "%s hurts" % attack.ability.id)
			_fixture.battle.leave(victim.combatant)
			victim.queue_free()
		_fixture.battle.leave(creature.combatant)
		creature.queue_free()


func test_beating_one_moves_no_ideology_of_its_own() -> void:
	var creature := _creature("lampwing", Vector3.ZERO)
	check_equal(creature.combatant.emblem, Emblem.Id.NONE, "holds none")
	creature.combatant.health.take(99999.0)
	await _fixture.pass_time(3.2)
	check(not creature.combatant.is_alive(), "gave up")


func test_a_fight_with_them_is_no_politics() -> void:
	var creature := _creature("tenant", Vector3.ZERO)
	_brain(creature).set_physics_process(false)
	var fights: Array[FightWatch] = []
	for minds_creatures: bool in [true, false]:
		var watch := FightWatch.new()
		watch.battle = _fixture.battle
		watch.minds_creatures = minds_creatures
		_fixture.add_child(watch)
		fights.append(watch)
	var visitor := _fixture.add_character("rusk", Vector3(0, 0, 9))
	_fixture.battle.hits.land(visitor.combatant, creature.combatant, BattleFixture.touch(), Vector3.ZERO)
	await _fixture.pass_time(0.1)
	check(fights[0].is_fighting, "a fight")
	check(not fights[1].is_fighting, "but not about who rules")


func test_a_light_calms_lampwings() -> void:
	var creature := _creature("lampwing", Vector3.ZERO)
	_brain(creature).territory.lure = Vector3(0, 1, 4)
	_fixture.add_character("rusk", Vector3(0, 0, 4))
	await _fixture.pass_time(3.0)
	check(creature.combatant.calm, "has other things in mind")
	check(creature.global_position.distance_to(Vector3(0, 0, 4)) < 4.0, "flies around the light")


func test_they_do_not_walk_over_an_edge() -> void:
	var creature := _creature("lampwing", Vector3(37, 0, 0))
	_brain(creature).territory.lure = Vector3(44, 1, 0)
	await _fixture.pass_time(5.0)
	check(creature.global_position.y > -0.5, "still up here")
	check(creature.global_position.x > 37.5, "but went as near as it could")


func test_whoever_falls_comes_back_home() -> void:
	var creature := _creature("tenant", Vector3(5, 0, 5))
	creature.global_position = Vector3(60, -20, 0)
	await _fixture.pass_time(0.5)
	check(creature.global_position.distance_to(Vector3(5, 0, 5)) < 2.0, "at home")
