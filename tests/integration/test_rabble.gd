extends TestCase
## What is thrown and what blows up, and the Rabble that lives by both.

const RABBLE := "rabble"

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null


func _definition() -> EnemyDefinition:
	return load("res://data/enemies/rabble.tres")


func _rabble(at: Vector3) -> Actor:
	return _fixture.add_enemy(RABBLE, Emblem.Id.TORCH, at, BattleFixture.ENEMY)


## One with a mind of its own.
func _minded(at: Vector3) -> Actor:
	return _fixture.add_minded(RABBLE, Emblem.Id.TORCH, at)


func _slay(victim: Actor, by: Actor, knockback := 0.0) -> void:
	var hit := HitDefinition.new()
	hit.damage = 100.0
	hit.knockback = knockback
	_fixture.battle.hits.land(by.combatant, victim.combatant, hit, by.global_position)


func test_a_firebomb_comes_down_where_its_target_stood() -> void:
	_fixture = BattleFixture.create(tree)
	var thrower := _rabble(Vector3.ZERO)
	var target := _fixture.add_character("oma", Vector3(0, 0, -7))
	var between := _fixture.add_character("ember", Vector3(0, 0, -3.5))
	var thrown: Array[Lob] = []
	_fixture.battle.lobbed.connect(func(lob: Lob) -> void: thrown.append(lob))
	await _fixture.pass_time(0.1)
	thrower.use(_definition().attacks[0].ability, Vector3.FORWARD, target.combatant)
	await _fixture.pass_time(0.85)
	check_equal(thrown.size(), 1, "it throws once")
	check(CombatantRegistry.flat_distance(thrown[0].goal, target.global_position) < 0.6, "at its target")
	check(target.combatant.health.ratio() == 1.0, "nobody is hurt while it flies")
	await _fixture.pass_time(0.9)
	check(target.combatant.health.ratio() < 1.0, "whoever stays is hurt")
	check_equal(target.combatant.marks.emblem, Emblem.Id.TORCH, "and marked")
	check(between.combatant.health.ratio() == 1.0, "it passes over whoever is in between")


func test_whoever_moves_on_is_not_hit() -> void:
	_fixture = BattleFixture.create(tree)
	var thrower := _rabble(Vector3.ZERO)
	var target := _fixture.add_character("oma", Vector3(0, 0, -7))
	await _fixture.pass_time(0.1)
	thrower.use(_definition().attacks[0].ability, Vector3.FORWARD, target.combatant)
	await _fixture.pass_time(0.85)
	target.global_position = Vector3(4, 0, -7)
	await _fixture.pass_time(1.2)
	check(target.combatant.health.ratio() == 1.0, "there is time to get away")


func test_a_fallen_one_blows_up_a_moment_later() -> void:
	_fixture = BattleFixture.create(tree)
	var fallen := _rabble(Vector3.ZERO)
	(fallen.get_node(^"Keg") as PowderKeg).setup(_fixture.battle, _definition().keg)
	var near := _fixture.add_character("oma", Vector3(0, 0, 1.6))
	var friend := _fixture.add_enemy("grunt", Emblem.Id.SWIFT, Vector3(1.8, 0, 0))
	var far := _fixture.add_enemy("grunt", Emblem.Id.SWIFT, Vector3(-6, 0, 0))
	await _fixture.pass_time(0.1)
	_slay(fallen, near)
	await _fixture.pass_time(_definition().keg.burning - 0.2)
	check(near.combatant.health.ratio() == 1.0 and friend.combatant.health.ratio() == 1.0, "not at once")
	await _fixture.pass_time(0.4)
	check(near.combatant.health.ratio() < 1.0, "it hurts the team")
	check(friend.combatant.health.ratio() < 0.9, "and its own side")
	check_equal(friend.combatant.marks.emblem, Emblem.Id.NONE, "which it does not mark")
	check(far.combatant.health.ratio() == 1.0, "but not those further away")


func test_one_keg_sets_off_the_next() -> void:
	_fixture = BattleFixture.create(tree)
	var row: Array[Actor] = []
	for index in 3:
		row.append(_rabble(Vector3(index * 2.0, 0, 0)))
		(row[index].get_node(^"Keg") as PowderKeg).setup(_fixture.battle, _definition().keg)
		row[index].combatant.health.take(_definition().max_health * 0.57) # hurt already
	var hero := _fixture.add_character("oma", Vector3(-1.5, 0, 0))
	var blasts := [0]
	_fixture.battle.detonated.connect(func(_by: Combatant, _blast: BlastDefinition, _at: Vector3) -> void: blasts[0] += 1)
	await _fixture.pass_time(0.1)
	_slay(row[0], hero)
	await _fixture.pass_time(_definition().keg.burning * 3.0 + 0.5)
	check_equal(blasts[0], 3, "all of them went off")


func test_the_blow_that_fells_it_throws_it() -> void:
	_fixture = BattleFixture.create(tree)
	var light := _rabble(Vector3(0, 0, -2))
	var ordinary := _fixture.add_enemy("grunt", Emblem.Id.SWIFT, Vector3(5, 0, -2))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	await _fixture.pass_time(0.1)
	_slay(light, hero, 8.0)
	_slay(ordinary, hero, 8.0)
	await _fixture.pass_time(0.9)
	check(light.global_position.z < -3.5, "it flies %.1f m" % (-2.0 - light.global_position.z))
	check_near(ordinary.global_position.z, -2.0, "others drop where they stood", 0.1)


func test_in_company_it_stays_and_alone_it_runs() -> void:
	_fixture = BattleFixture.create(tree)
	var first := _minded(Vector3(0, 0, -5))
	var second := _minded(Vector3(2, 0, -5))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	await _fixture.pass_time(2.0)
	check(not first.panicking and not second.panicking, "two of them are brave")
	_slay(second, hero)
	var longest: float = _definition().abilities().map(func(ability: AbilityDefinition) -> float: return ability.duration).max()
	for step in ceili((longest * 2.0 + _definition().fright.holds_out) / 0.1): # it finishes what it does, and may begin once more
		if not first.panicking:
			await _fixture.pass_time(0.1)
	var before := first.global_position.distance_to(hero.global_position)
	check(first.panicking, "the last one panics")
	await _fixture.pass_time(1.2)
	check(first.global_position.distance_to(hero.global_position) > before + 2.0, "and runs away")


func test_when_it_cannot_run_any_more_it_cowers() -> void:
	_fixture = BattleFixture.create(tree)
	var fright := _definition().fright
	var last := _minded(Vector3(0, 0, -5))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	var cowered := [false]
	last.abilities.started.connect(func(use: AbilityUse) -> void: cowered[0] = cowered[0] or use.ability == fright.giving_up)
	for step in ceili((fright.runs_for + fright.holds_out + 0.5) / 0.1):
		hero.global_position = last.global_position + Vector3(0, 0, 4) # always behind it
		await _fixture.pass_time(0.1)
	check(cowered[0], "it gives up")
	var there := last.global_position
	await _fixture.pass_time(1.0)
	check(last.global_position.distance_to(there) < 0.3, "and stays where it is")


func test_company_gives_courage_back() -> void:
	_fixture = BattleFixture.create(tree)
	var last := _minded(Vector3(0, 0, -5))
	_fixture.add_character("oma", Vector3.ZERO)
	await _fixture.pass_time(1.5)
	check(last.panicking, "alone")
	_fixture.add_enemy("grunt", Emblem.Id.SWIFT, last.global_position + Vector3(2, 0, 0))
	await _fixture.pass_time(0.2)
	check(not last.panicking, "not alone any more")


func test_it_always_belongs_to_torch() -> void:
	check_equal(_definition().emblem_for(Emblem.Id.CRADLE), Emblem.Id.TORCH, "whatever is asked for")
	check_equal((load("res://data/enemies/grunt.tres") as EnemyDefinition).emblem_for(Emblem.Id.CRADLE), Emblem.Id.CRADLE, "others wear any")
