extends TestCase
## The Stalker: it bleeds and hunts what is hurt, leaps away when pressed, and rages when wounded.

const STALKER := "stalker"

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null


func _definition() -> EnemyDefinition:
	return load("res://data/enemies/stalker.tres")


func _ability(id: StringName) -> AbilityDefinition:
	return _definition().abilities().filter(func(ability: AbilityDefinition) -> bool: return ability.id == id)[0]


func _strike(victim: Actor, by: Actor, times: int, damage := 0.1) -> void:
	var hit := HitDefinition.new()
	hit.damage = damage
	hit.poise_damage = 0.0
	hit.knockback = 0.0
	for index in times:
		_fixture.battle.hits.land(by.combatant, victim.combatant, hit, by.global_position)


## Lets time pass until [param enemy] begins [param ability], or until [param seconds] are over.
func _wait_for(enemy: Actor, ability: AbilityDefinition, seconds: float) -> bool:
	var begun := [false]
	var listen := func(use: AbilityUse) -> void: begun[0] = begun[0] or use.ability == ability
	enemy.abilities.started.connect(listen)
	for step in ceili(seconds / 0.1):
		if not begun[0]:
			await _fixture.pass_time(0.1)
	enemy.abilities.started.disconnect(listen)
	return begun[0]


func test_a_hit_hurts_more_the_more_its_victim_is_hurt() -> void:
	var hit := HitDefinition.new()
	hit.damage = 2.0
	check_near(hit.damage_to(0.1), 2.0, "an ordinary hit does not care")
	hit.savagery = 0.5
	check_near(hit.damage_to(1.0), 2.0, "nothing extra for the unhurt")
	check_near(hit.damage_to(0.5), 2.5, "half of it")
	check_near(hit.damage_to(0.0), 3.0, "all of it")


func test_its_second_claw_leaves_a_bleeding_wound() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _fixture.add_enemy(STALKER, Emblem.Id.FANG, Vector3.ZERO)
	var prey := _fixture.add_character("oma", Vector3(0, 0, -2))
	await _fixture.pass_time(0.1)
	beast.use(_ability(&"stalker_rake"), Vector3.FORWARD, prey.combatant)
	await _fixture.pass_time(0.75)
	check(prey.combatant.health.ratio() < 1.0, "the first one strikes")
	check(not prey.combatant.statuses.has(&"bleeding"), "without a wound")
	await _fixture.pass_time(0.4)
	check(prey.combatant.statuses.has(&"bleeding"), "the second one wounds")
	var before := prey.combatant.health.current
	await _fixture.pass_time(1.0)
	check(prey.combatant.health.current < before, "which goes on hurting")


func test_its_pounce_lands_where_it_was_marked() -> void:
	_fixture = BattleFixture.create(tree)
	var pounce := _ability(&"stalker_pounce")
	var beast := _fixture.add_enemy(STALKER, Emblem.Id.FANG, Vector3.ZERO)
	var prey := _fixture.add_character("oma", Vector3(0, 0, -7))
	var area := pounce.cues[0].danger(pounce)
	await _fixture.pass_time(0.1)
	beast.use(pounce, Vector3.FORWARD, prey.combatant)
	await _fixture.pass_time(pounce.lunge_start - 0.05)
	prey.global_position = Vector3(area.width / 2.0 + 2.0, 0, -7)
	await _fixture.pass_time(0.7)
	check(prey.combatant.health.ratio() == 1.0, "whoever steps out of the lane is safe")
	check(beast.global_position.z < -5.5, "it leaps %.1f m" % -beast.global_position.z)
	prey.global_position = Vector3(0, 0, beast.global_position.z - 6.0)
	await _fixture.pass_time(1.2)
	beast.use(pounce, Vector3.FORWARD, prey.combatant)
	await _fixture.pass_time(1.5)
	check(prey.combatant.statuses.has(&"bleeding"), "whoever stays is hit")


func test_pressed_hard_it_leaps_away() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _fixture.add_minded(STALKER, Emblem.Id.FANG, Vector3(0, 0, -2.5))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	await _fixture.pass_time(0.1)
	_strike(beast, hero, 2)
	check(not await _wait_for(beast, _ability(&"stalker_spring"), 0.5), "two hits do not trouble it")
	_strike(beast, hero, 4)
	var before := beast.global_position.distance_to(hero.global_position)
	check(await _wait_for(beast, _ability(&"stalker_spring"), 2.0), "more of them do")
	await _fixture.pass_time(0.8)
	check(beast.global_position.distance_to(hero.global_position) > before + 3.5, "it is out of reach")
	check(beast.motor.heading.dot(hero.global_position - beast.global_position) > 0.0, "and still faces its foe")


func test_wounded_it_rages_unless_it_is_interrupted() -> void:
	_fixture = BattleFixture.create(tree)
	var rage := _ability(&"stalker_rage")
	var beast := _fixture.add_minded(STALKER, Emblem.Id.FANG, Vector3(0, 0, -6))
	_fixture.add_character("oma", Vector3.ZERO)
	await _fixture.pass_time(0.1)
	beast.combatant.health.take(beast.combatant.health.maximum * 0.55)
	check(await _wait_for(beast, rage, 3.0), "it roars")
	await _fixture.pass_time(1.0)
	beast.stagger()
	await _fixture.pass_time(1.0)
	check(not beast.combatant.statuses.has(&"fury"), "whoever breaks its poise in time is spared")
	beast.cooldowns.advance(rage.cooldown)
	check(await _wait_for(beast, rage, 6.0), "it tries again")
	await _fixture.pass_time(1.7)
	check(beast.combatant.statuses.has(&"fury"), "and then it is furious")


func test_it_comes_back_sooner_for_whoever_is_hurt() -> void:
	var unhurt := await _attacks_on(1.0)
	var hurt := await _attacks_on(0.1)
	check(hurt > unhurt, "%d attacks on the unhurt, %d on the hurt" % [unhurt, hurt])


func _attacks_on(health: float) -> int:
	seed(7)
	_fixture = BattleFixture.create(tree)
	var beast := _fixture.add_minded(STALKER, Emblem.Id.FANG, Vector3(0, 0, -5))
	var prey := _fixture.add_character("oma", Vector3.ZERO)
	await _fixture.pass_time(0.1)
	prey.combatant.health.take(prey.combatant.health.maximum * (1.0 - health))
	prey.protected = true
	var begun := [0]
	beast.abilities.started.connect(func(_use: AbilityUse) -> void: begun[0] += 1)
	await _fixture.pass_time(30.0)
	_fixture.free()
	_fixture = null
	return begun[0]


func test_it_always_belongs_to_fang() -> void:
	check_equal(_definition().emblem_for(Emblem.Id.TORCH), Emblem.Id.FANG, "whatever is asked for")


func test_its_fury_can_be_seen() -> void:
	_fixture = BattleFixture.create(tree)
	var glow := StatusGlow.new()
	glow.battle = _fixture.battle
	_fixture.add_child(glow)
	var beast := _fixture.add_enemy(STALKER, Emblem.Id.FANG, Vector3.ZERO)
	var looks := ShineProbe.new()
	beast.add_child(looks)
	beast.move_child(looks, 0) # before the looks it came with
	var fury: StatusDefinition = load("res://data/statuses/fury.tres")
	beast.combatant.statuses.apply(load("res://data/statuses/bleeding.tres"), beast.combatant)
	await _fixture.pass_time(0.6)
	check_equal(looks.strength, 0.0, "not every status shows")
	beast.combatant.statuses.apply(fury, beast.combatant)
	await _fixture.pass_time(0.6)
	check_equal(looks.strength, 1.0, "it shines")
	beast.combatant.statuses.remove(&"fury")
	await _fixture.pass_time(0.6)
	check_equal(looks.strength, 0.0, "until it is over")


class ShineProbe extends ActorVisual:
	var strength := 0.0

	func shine(value: float) -> void:
		strength = value
