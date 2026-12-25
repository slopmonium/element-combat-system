extends TestCase
## The Homestead: it shelters whoever is near it, hides in its shell when pressed, and loses its temper
## when a companion falls.

const HOMESTEAD := "homestead"

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null


func _definition() -> EnemyDefinition:
	return load("res://data/enemies/homestead.tres")


func _ability(id: StringName) -> AbilityDefinition:
	return _definition().abilities().filter(func(ability: AbilityDefinition) -> bool: return ability.id == id)[0]


## One that shelters others but has no mind of its own.
func _tortoise(at: Vector3) -> Actor:
	var beast := _fixture.add_enemy(HOMESTEAD, Emblem.Id.CRADLE, at, BattleFixture.ENEMY)
	(beast.get_node(^"Shelter") as Shelter).setup(_fixture.battle, _definition().shelter)
	return beast


func _companion(at: Vector3) -> Actor:
	return _fixture.add_enemy("grunt", Emblem.Id.TORCH, at)


func _strike(victim: Actor, by: Actor, damage := 0.1, poise := 0.0) -> float:
	var hit := HitDefinition.new()
	hit.damage = damage
	hit.poise_damage = poise
	hit.knockback = 0.0
	var before := victim.combatant.health.current
	_fixture.battle.hits.land(by.combatant, victim.combatant, hit, by.global_position)
	return before - victim.combatant.health.current


func _is_sheltered(actor: Actor) -> bool:
	return actor.combatant.statuses.has(&"sheltered")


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


func test_it_shelters_whoever_is_near_it() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	var near := _companion(Vector3(4, 0, 0))
	var far := _companion(Vector3(14, 0, 0))
	var hero := _fixture.add_character("oma", Vector3(0, 0, 4))
	await _fixture.pass_time(0.4)
	check(_is_sheltered(near), "whoever is near")
	check(not _is_sheltered(far), "not who is far away")
	check(not _is_sheltered(beast), "not itself")
	check(not _is_sheltered(hero), "and not its foes")
	check_near(_strike(near, hero), _strike(far, hero) * 0.5, "they are hurt half as much", 0.5)
	near.global_position = Vector3(14, 0, 3)
	await _fixture.pass_time(0.4)
	check(not _is_sheltered(near), "whoever is lured away loses it")


func test_two_of_them_do_not_shelter_each_other() -> void:
	_fixture = BattleFixture.create(tree)
	var one := _tortoise(Vector3.ZERO)
	var other := _tortoise(Vector3(5, 0, 0))
	await _fixture.pass_time(0.4)
	check(not _is_sheltered(one) and not _is_sheltered(other), "or they would never fall")


func test_its_shelter_fails_while_it_reels() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	var near := _companion(Vector3(4, 0, 0))
	await _fixture.pass_time(0.4)
	beast.stagger()
	await _fixture.pass_time(0.4)
	check(not _is_sheltered(near), "while it reels")
	await _fixture.pass_time(_definition().stagger_duration)
	check(_is_sheltered(near), "it comes back")
	beast.combatant.health.take(beast.combatant.health.maximum * 2.0)
	await _fixture.pass_time(0.4)
	check(not _is_sheltered(near), "and is gone once it is defeated")


func test_its_shelter_is_gone_with_it() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	var near := _companion(Vector3(4, 0, 0))
	await _fixture.pass_time(0.4)
	_fixture.battle.leave(beast.combatant)
	beast.queue_free()
	await _fixture.pass_time(0.2)
	check(not _is_sheltered(near), "nobody keeps it")


func test_in_its_shell_it_is_hard_to_hurt_but_not_to_break() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	var hero := _fixture.add_character("oma", Vector3(0, 0, -3))
	hero.protected = true
	await _fixture.pass_time(0.1)
	var bare := _strike(beast, hero)
	beast.use(_ability(&"homestead_withdraw"), Vector3.FORWARD, null)
	await _fixture.pass_time(0.6)
	check_near(_strike(beast, hero), bare * 0.3, "most of it bounces off", 0.5)
	_strike(beast, hero, 0.1, _definition().max_poise * 2.0)
	check(beast.is_helpless(), "its poise breaks as ever")
	check(not beast.combatant.statuses.has(&"shelled"), "and then the shell is open")


func test_it_bursts_out_of_its_shell_where_that_was_marked() -> void:
	_fixture = BattleFixture.create(tree)
	var withdraw := _ability(&"homestead_withdraw")
	var area := withdraw.cues[1].danger(withdraw)
	check_equal(area.arc, 360.0, "all around")
	var beast := _tortoise(Vector3.ZERO)
	var near := _fixture.add_character("oma", Vector3(0, 0, -area.length + 1.0))
	var away := _fixture.add_character("ember", Vector3(0, 0, area.length + 1.0))
	await _fixture.pass_time(0.1)
	beast.use(withdraw, Vector3.FORWARD, null)
	await _fixture.pass_time(4.0)
	check(near.combatant.health.ratio() == 1.0, "there is time to leave")
	await _fixture.pass_time(0.4)
	check(near.combatant.health.ratio() < 1.0, "whoever stays is thrown back")
	check(away.combatant.health.ratio() == 1.0, "whoever left is safe")
	await _fixture.pass_time(0.8)
	check(not beast.combatant.statuses.has(&"shelled"), "and it is out of its shell")


func test_pressed_hard_it_hides() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _fixture.add_minded(HOMESTEAD, Emblem.Id.CRADLE, Vector3(0, 0, -4))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	hero.protected = true
	await _fixture.pass_time(0.1)
	for index in 8:
		_strike(beast, hero)
	check(await _wait_for(beast, _ability(&"homestead_withdraw"), 4.0), "in its shell")


func test_it_loses_its_temper_when_a_companion_falls() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _fixture.add_minded(HOMESTEAD, Emblem.Id.CRADLE, Vector3(0, 0, -5))
	var fallen := _companion(Vector3(3, 0, -5))
	var other := _companion(Vector3(-3, 0, -5))
	var hero := _fixture.add_character("oma", Vector3.ZERO)
	hero.protected = true
	await _fixture.pass_time(0.4)
	check(_is_sheltered(other), "until then it shelters them")
	_strike(fallen, hero, 100.0)
	check(await _wait_for(beast, _ability(&"homestead_grief"), 4.0), "it bellows")
	await _fixture.pass_time(2.2)
	check(beast.combatant.statuses.has(&"wrath"), "and is furious")
	check(not _is_sheltered(other), "it forgets to shelter the others")
	await _fixture.pass_time(12.5)
	other.global_position = beast.global_position + Vector3(4, 0, 0) # it went after its foe
	await _fixture.pass_time(0.4)
	check(_is_sheltered(other), "until it has calmed down")


func test_whoever_breaks_its_poise_in_time_is_spared_its_temper() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	await _fixture.pass_time(0.1)
	beast.use(_ability(&"homestead_grief"), Vector3.FORWARD, null)
	await _fixture.pass_time(1.0)
	beast.stagger()
	await _fixture.pass_time(1.5)
	check(not beast.combatant.statuses.has(&"wrath"), "it is not angry")


func test_it_only_misses_companions_near_it() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	var ordeal := Ordeal.new(beast.combatant, _fixture.battle.dealer)
	var hero := _fixture.add_character("oma", Vector3(0, 0, -3))
	_strike(_companion(Vector3(Ordeal.SIGHT + 5.0, 0, 0)), hero, 100.0)
	check_equal(ordeal.losses_within(5.0), 0, "one far away is not missed")
	_strike(_companion(Vector3(5, 0, 0)), hero, 100.0)
	check_equal(ordeal.losses_within(5.0), 1, "one nearby is")
	ordeal.advance(6.0)
	check_equal(ordeal.losses_within(5.0), 0, "for a while")


func test_its_shards_come_down_one_after_the_other() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	var hero := _fixture.add_character("oma", Vector3(0, 0, -9))
	var thrown: Array[BlastDefinition.Style] = []
	_fixture.battle.lobbed.connect(func(lob: Lob) -> void: thrown.append(lob.definition.blast.style))
	await _fixture.pass_time(0.1)
	beast.use(_ability(&"homestead_shards"), Vector3.FORWARD, hero.combatant)
	await _fixture.pass_time(1.6)
	check_equal(thrown, [BlastDefinition.Style.CRYSTAL, BlastDefinition.Style.CRYSTAL, BlastDefinition.Style.CRYSTAL] as Array[BlastDefinition.Style], "three of crystal")
	check(hero.combatant.health.ratio() == 1.0, "they take their time")
	await _fixture.pass_time(1.2)
	check(hero.combatant.health.ratio() < 1.0, "and hurt whoever stays")


func test_a_strand_leads_to_each_who_is_sheltered() -> void:
	_fixture = BattleFixture.create(tree)
	var looks := ShelterVfx.new()
	looks.battle = _fixture.battle
	_fixture.add_child(looks)
	var beast := _tortoise(Vector3.ZERO)
	await _fixture.pass_time(0.4)
	check_equal(_count(beast, ShelterLook), 0, "nothing to see while it is alone")
	_companion(Vector3(4, 0, 0))
	_companion(Vector3(-4, 0, 0))
	await _fixture.pass_time(0.4)
	check_equal(_count(beast, ShelterLook), 1, "the ground shows how far it reaches")
	check_equal(_count(beast, ShelterThread), 2, "a strand for each")
	beast.stagger()
	await _fixture.pass_time(1.0)
	check_equal(_count(beast, ShelterLook), 0, "gone while it reels")


func _count(under: Node, kind: Script) -> int:
	return under.find_children("*", "", true, false).filter(func(node: Node) -> bool: return is_instance_of(node, kind)).size()


func test_dust_comes_out_of_all_the_ground_it_shakes() -> void:
	_fixture = BattleFixture.create(tree)
	var beast := _tortoise(Vector3.ZERO)
	var effects := EffectFactory.new()
	var quakes := QuakeVfx.new()
	quakes.battle = _fixture.battle
	quakes.effects = effects
	effects.add_child(quakes)
	_fixture.add_child(effects)
	for blow: Array in [[&"homestead_snap", 0], [&"homestead_stomp", 1], [&"homestead_withdraw", 1]]:
		for cue in _ability(blow[0]).cues:
			if cue is StrikeCue:
				_fixture.battle.swing(beast.combatant, (cue as StrikeCue).hit, Vector3.FORWARD)
		var bursts := effects.get_children().filter(func(child: Node) -> bool: return child is GroundBurst)
		check_equal(bursts.size(), blow[1], "%s shakes the ground" % blow[0])
		for burst: GroundBurst in bursts:
			burst.free()
