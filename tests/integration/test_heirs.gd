extends TestCase
## The Heirs: three knights and one crown, which falls off whoever reels, and which their foe can take.

const WHOLE_HIT := 1000.0

var _fixture: BattleFixture
var _succession: Succession
var _heirs: Array[Actor] = []


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null
	_heirs.clear()


## All three some metres away from somebody, who cannot be hurt.
func _meet(foe := "verity", at := Vector3(0, 0, 6)) -> Actor:
	_fixture = BattleFixture.create(tree)
	_succession = Succession.new()
	_fixture.add_child(_succession)
	_succession.setup(_fixture.battle)
	var places: Array[Vector3] = [Vector3(0, 0, -3), Vector3(-3, 0, -3), Vector3(3, 0, -3)]
	for index in 3:
		var heir := _fixture.add_minded(["heirs", "heirs/spear", "heirs/shield"][index], Emblem.Id.CROWN, places[index])
		_heirs.append(heir)
		_succession.welcome(heir)
	var hero := _fixture.add_character(foe, at)
	hero.protected = true
	await _fixture.pass_time(0.1)
	return hero


func _crown() -> Crown:
	return _succession.crown


func _wearer() -> Actor:
	return _crown().bearer.body as Actor if _crown().place == Crown.Spot.WORN else null


## Waits until something is so. Returns whether it ever was.
func _until(it_is_so: Callable, seconds: float) -> bool:
	for step in ceili(seconds / 0.05):
		if it_is_so.call():
			return true
		await _fixture.pass_time(0.05)
	return it_is_so.call()


func _fell(heir: Actor, by: Actor) -> void:
	_fixture.battle.dealer.deal(by.combatant, heir.combatant, heir.combatant.health.maximum * 2.0, HitReport.Kind.HIT)


func _shake(heir: Actor, by: Actor, poise: float) -> void:
	var hit := BattleFixture.touch()
	hit.poise_damage = poise
	_fixture.battle.hits.land(by.combatant, heir.combatant, hit, by.global_position)


func test_the_eldest_begins_with_the_crown_and_is_larger_and_stronger() -> void:
	await _meet()
	await _fixture.pass_time(0.8)
	var eldest := _heirs[0]
	check_equal(_wearer(), eldest, "the eldest wears it")
	check_near(eldest.combatant.height, 2.6, "it is as tall as was planned", 0.02)
	check_near(_heirs[1].combatant.growth, 1.0, "the others stay as they are")
	check(eldest.combatant.stats.value(Stat.Id.DAMAGE) > _heirs[1].combatant.stats.value(Stat.Id.DAMAGE), "it hits harder")


func test_a_larger_one_reaches_further() -> void:
	var hit := HitDefinition.new()
	hit.reach = 3.0
	check_near(hit.grown(1.3).reach, 3.9, "as much as it is larger")
	check_near(hit.reach, 3.0, "and nobody else does")
	var area := DangerArea.fan(3.0, 360.0)
	area.widen(1.3)
	check_near(area.length, 3.9, "which the ground shows as well")


func test_the_crown_falls_off_whoever_reels() -> void:
	var hero: Actor = await _meet()
	hero.combatant.on_field = false
	await _fixture.pass_time(0.6)
	_heirs[0].stagger()
	check_equal(_crown().place, Crown.Spot.ROLLING, "it rolls away")
	await _fixture.pass_time(1.0)
	check_equal(_crown().place, Crown.Spot.LYING, "and comes to rest")
	check_near(_heirs[0].combatant.growth, 1.0, "it is no larger than the others now")
	check(not _heirs[0].combatant.statuses.has(&"crowned"), "nor stronger")
	check(CombatantRegistry.flat_distance(_crown().goal, _heirs[0].global_position) > 3.0, "it is out of reach")


func test_torch_shakes_the_crown_off_faster() -> void:
	var hero: Actor = await _meet("ember")
	check_equal(hero.combatant.emblem, Emblem.Id.TORCH, "she is of Torch")
	_shake(_heirs[1], hero, _heirs[1].definition.max_poise * 0.6)
	_shake(_heirs[0], hero, _heirs[0].definition.max_poise * 0.6)
	check(not _heirs[1].is_helpless(), "whoever has no crown stands this")
	check(_heirs[0].is_helpless(), "whoever wears it does not")


func test_another_heir_runs_for_it_and_puts_it_on() -> void:
	await _meet("verity", Vector3(0, 0, 12))
	_heirs[0].stagger(6.0)
	check(await _until(func() -> bool: return _crown().place == Crown.Spot.CARRIED, 6.0), "somebody picks it up")
	var heir := _crown().bearer.body as Actor
	check(heir != _heirs[0], "one who does not reel")
	check(await _until(func() -> bool: return _wearer() == heir, 2.0), "and puts it on")
	await _fixture.pass_time(0.7)
	check_near(heir.combatant.growth, 1.3, "now it is the larger one")


func test_whoever_is_stopped_while_taking_it_drops_it() -> void:
	await _meet("verity", Vector3(0, 0, 12))
	_heirs[0].stagger(9.0)
	check(await _until(func() -> bool: return _crown().place == Crown.Spot.CARRIED, 6.0), "somebody picks it up")
	(_crown().bearer.body as Actor).stagger(3.0)
	check_equal(_crown().place, Crown.Spot.ROLLING, "it falls again")


func test_the_player_can_take_it_first() -> void:
	var hero: Actor = await _meet()
	var friend := _fixture.add_character("wren", Vector3(0, 0, 9))
	friend.set_on_field(false)
	_heirs[0].stagger()
	await _fixture.pass_time(0.5)
	hero.global_position = _crown().goal
	check(await _until(func() -> bool: return _crown().place == Crown.Spot.STOLEN, 1.0), "walking over it is enough")
	check_near(hero.combatant.stats.value(Stat.Id.DAMAGE), 1.35, "it hits harder")
	check_near(friend.combatant.stats.value(Stat.Id.DAMAGE), 1.35, "and so does the bench")
	for heir in _heirs:
		check(heir.combatant.statuses.has(&"robbed"), "every heir minds")
		check(EnemyBrain.of(heir).impatient, "and none waits for its turn")
	hero.set_on_field(false)
	friend.set_on_field(true)
	await _fixture.pass_time(0.1)
	check_equal(_crown().bearer, friend.combatant, "the crown goes with whoever is on the field")
	friend.protected = true
	check(await _until(func() -> bool: return _crown().place == Crown.Spot.ROLLING, 10.5), "after ten seconds it is over")
	check_near(friend.combatant.stats.value(Stat.Id.DAMAGE), 1.0, "nobody hits harder now")
	check(not EnemyBrain.of(_heirs[1]).impatient, "and they take turns again")


func test_whoever_makes_the_player_reel_gets_it_back() -> void:
	var hero: Actor = await _meet()
	_heirs[0].stagger()
	await _fixture.pass_time(0.5)
	hero.global_position = _crown().goal
	await _until(func() -> bool: return _crown().place == Crown.Spot.STOLEN, 1.0)
	hero.stagger(1.0)
	check(await _until(func() -> bool: return _crown().place == Crown.Spot.ROLLING, 0.2), "it falls")
	check(not hero.combatant.statuses.has(&"stolen_crown"), "and its strength is gone")


func test_the_wearer_has_the_others_strike_together() -> void:
	var hero: Actor = await _meet()
	check(await _until(func() -> bool: return _heirs[0].abilities.is_busy() and _heirs[0].abilities.current.ability.id == &"heir_order", 60.0), "it gives an order") # they wait until nobody is in the middle of a blow
	var strikes: Array[StringName] = []
	for heir in [_heirs[1], _heirs[2]] as Array[Actor]:
		heir.abilities.started.connect(func(use: AbilityUse) -> void: strikes.append(use.ability.id))
	await _fixture.pass_time(1.1)
	check(strikes.is_empty() or not strikes.has(&"heir_charge"), "nobody strikes before the sign")
	check(await _until(func() -> bool: return strikes.has(&"heir_charge") and strikes.has(&"heir_rush"), 0.5), "then both do at once")
	check(hero.combatant.is_alive(), "their foe has seen it coming")


func test_stopping_the_order_stops_them_all() -> void:
	await _meet()
	await _until(func() -> bool: return _heirs[0].abilities.is_busy() and _heirs[0].abilities.current.ability.id == &"heir_order", 60.0)
	check(EnemyBrain.of(_heirs[1]).duty is StandByDuty, "they wait for the sign")
	_heirs[0].stagger()
	check(not EnemyBrain.of(_heirs[1]).duty is StandByDuty and not EnemyBrain.of(_heirs[2]).duty is StandByDuty, "which does not come")


func test_each_defeat_makes_the_others_stronger_and_the_last_keeps_the_crown() -> void:
	var hero: Actor = await _meet("verity", Vector3(0, 0, 12))
	_fell(_heirs[2], hero)
	var once := _heirs[1].combatant.stats.value(Stat.Id.DAMAGE)
	check(once > 1.0, "the others are stronger")
	_fell(_heirs[0], hero)
	check(_heirs[1].combatant.stats.value(Stat.Id.DAMAGE) > once, "and stronger still")
	check_equal(_crown().place, Crown.Spot.ROLLING, "the crown falls off the dead")
	check(await _until(func() -> bool: return _wearer() == _heirs[1], 8.0), "the last one takes it")
	_heirs[1].stagger()
	check_equal(_wearer(), _heirs[1], "and keeps it")
	_fell(_heirs[1], hero)
	check(await _until(func() -> bool: return _crown() == null, 6.0), "without heirs it is gone")


func test_the_crown_rolls_where_there_is_room() -> void:
	await _meet()
	var foe := Vector3(0, 0, 2)
	var heirs: Array[Vector3] = [Vector3(-4, 0, 0), Vector3(4, 0, 0)]
	var goal := CrownCourse.find(_succession, Vector3.ZERO, 5.5, foe, heirs, 1.5)
	check_near(CombatantRegistry.flat_distance(goal, Vector3.ZERO), 5.5, "it rolls as far as it should", 0.1)
	var nearest := minf(CombatantRegistry.flat_distance(goal, heirs[0]), CombatantRegistry.flat_distance(goal, heirs[1]))
	check_near(CombatantRegistry.flat_distance(goal, foe) - nearest, 1.5, "and both sides have to run", 0.8)
	var edge := CrownCourse.find(_succession, Vector3(38, 0, 0), 5.5, foe, heirs, 1.5)
	check(edge.x < 40.0, "it never rolls over an edge")


func test_they_come_together() -> void:
	var heirs: EnemyDefinition = load("res://data/enemies/heirs.tres")
	check_equal(heirs.numbers(), 3, "three at once")
	check_equal(heirs.called(), "Heirs", "under one name")
	check_equal(EnemySpawner.archetypes().filter(func(kind: EnemyDefinition) -> bool: return kind.claim != null).size(), 1, "and one button")
