extends TestCase
## The Harrier: it never lands. Its dive brings it down if it strikes nobody, and there it is easy prey.

const HARRIER := "harrier"

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null


func _definition() -> EnemyDefinition:
	return load("res://data/enemies/harrier.tres")


func _ability(id: StringName) -> AbilityDefinition:
	return _definition().abilities().filter(func(ability: AbilityDefinition) -> bool: return ability.id == id)[0]


## It dives at somebody 6 m away.
func _dive(prey: Actor) -> Actor:
	var bird := _fixture.add_enemy(HARRIER, Emblem.Id.SWIFT, Vector3.ZERO)
	await _fixture.pass_time(0.1)
	bird.use(_ability(&"harrier_dive"), Vector3.FORWARD, prey.combatant)
	return bird


func test_a_dive_that_strikes_ends_in_the_air() -> void:
	_fixture = BattleFixture.create(tree)
	var prey := _fixture.add_character("oma", Vector3(0, 0, -6))
	var bird := await _dive(prey)
	await _fixture.pass_time(1.8)
	check(prey.combatant.health.ratio() < 1.0, "it strikes")
	check(not bird.is_helpless(), "and rises again")
	check(bird.global_position.z < -9.0, "far behind its prey, after %.1f m" % -bird.global_position.z)


func test_a_dive_past_everybody_brings_it_down() -> void:
	_fixture = BattleFixture.create(tree)
	var prey := _fixture.add_character("oma", Vector3(0, 0, -6))
	var bird := await _dive(prey)
	var area := _ability(&"harrier_dive").cues[0].danger(_ability(&"harrier_dive"))
	await _fixture.pass_time(0.85)
	prey.global_position.x = area.width / 2.0 + 1.0
	await _fixture.pass_time(0.95)
	check(prey.combatant.health.ratio() == 1.0, "whoever steps out of the marked lane is safe")
	check(bird.is_helpless(), "it lies on the ground")
	await _fixture.pass_time(2.6)
	check(bird.is_helpless(), "for long enough to be struck")
	await _fixture.pass_time(1.0)
	check(not bird.is_helpless(), "but not for ever")


func test_somebody_who_dodges_through_a_dive_brings_it_down_as_well() -> void:
	_fixture = BattleFixture.create(tree)
	var prey := _fixture.add_character("oma", Vector3(0, 0, -6))
	var bird := await _dive(prey)
	await _fixture.pass_time(1.1)
	prey.use(load("res://data/abilities/dodge.tres"), Vector3.BACK, null)
	await _fixture.pass_time(0.7)
	check(prey.combatant.health.ratio() == 1.0, "it was not struck")
	check(bird.is_helpless(), "it lies on the ground")


func test_on_the_ground_it_is_struck_there() -> void:
	_fixture = BattleFixture.create(tree)
	var bird := _fixture.add_enemy(HARRIER, Emblem.Id.SWIFT, Vector3.ZERO)
	await _fixture.pass_time(0.1)
	var flying := bird.combatant.heart.y
	check(flying > 1.2, "in the air its heart is %.2f m up" % flying)
	bird.stagger(1.0)
	await _fixture.pass_time(0.1)
	check(bird.combatant.heart.y < 0.6, "on the ground %.2f m" % bird.combatant.heart.y)
	await _fixture.pass_time(1.2)
	check_near(bird.combatant.heart.y, flying, "it has risen")


func test_its_gust_pushes_away_and_slows() -> void:
	_fixture = BattleFixture.create(tree)
	var bird := _fixture.add_enemy(HARRIER, Emblem.Id.SWIFT, Vector3.ZERO)
	var foe := _fixture.add_character("oma", Vector3(0, 0, -3))
	await _fixture.pass_time(0.1)
	bird.use(_ability(&"harrier_gust"), Vector3.FORWARD, foe.combatant)
	await _fixture.pass_time(1.8)
	check(foe.global_position.z < -4.0, "it stands %.1f m away" % -foe.global_position.z)
	check(foe.combatant.statuses.has(&"becalmed"), "and is slowed")


func test_pressed_hard_it_soars_away() -> void:
	_fixture = BattleFixture.create(tree)
	var bird := _fixture.add_minded(HARRIER, Emblem.Id.SWIFT, Vector3(0, 0, -2.5))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	await _fixture.pass_time(0.1)
	for index in 5:
		_fixture.battle.hits.land(hero.combatant, bird.combatant, BattleFixture.touch(), hero.global_position)
	await _fixture.pass_time(1.0)
	check(bird.global_position.distance_to(hero.global_position) > 7.0, "it is out of reach")
	check(not bird.is_helpless(), "and still in the air")


func test_what_it_soars_away_for_is_a_dive() -> void:
	_fixture = BattleFixture.create(tree)
	var bird := _fixture.add_minded(HARRIER, Emblem.Id.SWIFT, Vector3(0, 0, -2.5))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	var begun: Array[StringName] = []
	bird.abilities.started.connect(func(use: AbilityUse) -> void: begun.append(use.ability.id))
	await _fixture.pass_time(0.1)
	for index in 3:
		_fixture.battle.hits.land(hero.combatant, bird.combatant, BattleFixture.touch(), hero.global_position)
	await _fixture.pass_time(1.6)
	check_equal(begun, [&"harrier_soar", &"harrier_dive"] as Array[StringName], "at once, without a rest")


func test_whoever_falls_from_the_ground_lies_there_already() -> void:
	var visual: SculptedVisual = _definition().visual.instantiate()
	var moves := visual.moves()
	var joints := moves.joints
	var lying := joints.place_of(moves.find(&"dazed").sample(0.0) as JointPose, JointTree.HEAD).origin
	var after := joints.place_of(moves.find(&"defeat_lying").sample(0.0) as JointPose, JointTree.HEAD).origin
	check(lying.distance_to(after) < 0.05, "its last move begins where it lay")
	check(lying.y < 0.6, "which is on the ground")
	visual.free()
