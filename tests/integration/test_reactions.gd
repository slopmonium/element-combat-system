extends TestCase

const E := Emblem.Id

var _fixture: BattleFixture
var _reports: Array[ReactionReport] = []


func after_each() -> void:
	if _fixture:
		_fixture.free()


func _begin() -> Battle:
	_fixture = BattleFixture.create(tree)
	_fixture.battle.reactions.reacted.connect(func(report: ReactionReport) -> void: _reports.append(report))
	return _fixture.battle


func _touch(battle: Battle, attacker: Actor, victim: Actor) -> void:
	battle.hits.land(attacker.combatant, victim.combatant, BattleFixture.touch(), attacker.global_position)


func test_two_ideas_react_and_push_the_compass() -> void:
	var battle := _begin()
	var crown := _fixture.add_character("verity", Vector3.ZERO)
	var torch := _fixture.add_character("ember", Vector3.ZERO)
	var victim := _fixture.add_enemy("heavy", E.SWIFT, Vector3(2, 0, 0))
	_touch(battle, crown, victim)
	check_equal(victim.combatant.marks.emblem, E.CROWN, "marked")
	_touch(battle, torch, victim)
	check_equal(_reports.size(), 1, "one reaction")
	check_equal(_reports[0].definition.display_name, "Revolution", "the right one")
	check_equal(Emblem.nearest(battle.compass.position), E.TORCH, "compass moved toward the trigger")
	await _fixture.pass_time(0.3)
	check(_reports[0].damage > 400.0, "Schism hurts")
	check(victim.combatant.statuses.has(&"toppled"), "victim is toppled")


func test_enemies_react_on_players_with_the_milder_version() -> void:
	var battle := _begin()
	var player := _fixture.add_character("oma", Vector3.ZERO)
	var crown := _fixture.add_enemy("grunt", E.CROWN, Vector3(2, 0, 0))
	var fang := _fixture.add_enemy("grunt", E.FANG, Vector3(-2, 0, 0))
	_touch(battle, crown, player)
	_touch(battle, fang, player)
	check_equal(_reports[0].faction, Faction.Id.ENEMY, "credited to the enemy")
	check(player.combatant.statuses.has(&"leashed"), "leashed")
	check(not player.combatant.statuses.has(&"tamed"), "not tamed")
	check_equal(player.combatant.allegiance(), Faction.Id.PLAYER, "still loyal")


func test_marking_with_its_own_emblem_is_ordinary() -> void:
	var battle := _begin()
	var crown := _fixture.add_character("verity", Vector3.ZERO)
	var believer := _fixture.add_enemy("grunt", E.CROWN, Vector3(2, 0, 0))
	_touch(battle, crown, believer)
	check_equal(believer.combatant.marks.emblem, E.CROWN, "marked like anyone else")


func test_tamed_enemies_change_sides() -> void:
	var battle := _begin()
	var crown := _fixture.add_character("verity", Vector3.ZERO)
	var fang := _fixture.add_character("rusk", Vector3.ZERO)
	var victim := _fixture.add_enemy("grunt", E.SWIFT, Vector3(2, 0, 0))
	var other := _fixture.add_enemy("grunt", E.SWIFT, Vector3(4, 0, 0))
	_touch(battle, crown, victim)
	_touch(battle, fang, victim)
	check(victim.combatant.is_hostile_to(other.combatant), "attacks its friend")
	check(other.combatant.is_hostile_to(victim.combatant), "its friend fights back")
	check(not victim.combatant.is_hostile_to(crown.combatant), "leaves the player alone")
	check(crown.combatant.is_hostile_to(victim.combatant), "can still be attacked")


func test_the_hit_that_wakes_a_sleeper_is_stronger() -> void:
	var battle := _begin()
	var veil := _fixture.add_character("isolde", Vector3.ZERO)
	var cradle := _fixture.add_character("oma", Vector3.ZERO)
	var victim := _fixture.add_enemy("heavy", E.SWIFT, Vector3(2, 0, 0))
	_touch(battle, veil, victim)
	_touch(battle, cradle, victim)
	check(victim.is_helpless(), "asleep")
	var hit := HitDefinition.new()
	var first := battle.hits.land(veil.combatant, victim.combatant, hit, Vector3.ZERO)
	var second := battle.hits.land(veil.combatant, victim.combatant, hit, Vector3.ZERO)
	check(first.amount > second.amount * 2.0, "waking hit is much stronger")
	check(not victim.is_helpless(), "awake")


func test_feud_shares_damage_with_companions() -> void:
	var battle := _begin()
	var cradle := _fixture.add_character("oma", Vector3.ZERO)
	var torch := _fixture.add_character("ember", Vector3.ZERO)
	var victim := _fixture.add_enemy("heavy", E.SWIFT, Vector3(2, 0, 0))
	var friend := _fixture.add_enemy("heavy", E.SWIFT, Vector3(4, 0, 0))
	_touch(battle, cradle, victim)
	_touch(battle, torch, victim)
	var before := friend.combatant.health.current
	battle.hits.land(torch.combatant, victim.combatant, HitDefinition.new(), Vector3.ZERO)
	check(friend.combatant.health.current < before, "the friend was hurt too")


func test_every_reaction_runs_for_both_sides() -> void:
	var battle := _begin()
	for reaction in battle.rules.reactions.all():
		var a := _fixture.add_enemy("grunt", reaction.first, Vector3(1, 0, 0))
		var b := _fixture.add_enemy("grunt", reaction.second, Vector3(-1, 0, 0))
		var player := _fixture.add_character("oma", Vector3.ZERO)
		_touch(battle, a, player)
		_touch(battle, b, player)
		await _fixture.pass_time(2.3)
		for actor: Actor in [a, b, player]:
			battle.leave(actor.combatant)
			actor.queue_free()
	check_equal(_reports.size(), 15, "all fifteen fired")


func test_followers_of_the_ruler_get_its_law() -> void:
	var battle := _begin()
	var fang := _fixture.add_character("rusk", Vector3.ZERO)
	var veil := _fixture.add_character("isolde", Vector3.ZERO)
	battle.compass.push(E.FANG, 0.8, Faction.Id.PLAYER)
	check_near(fang.combatant.stats.value(Stat.Id.WOUNDED_DAMAGE), 0.35, "follower")
	check_near(veil.combatant.stats.value(Stat.Id.DAMAGE), 0.8, "opposite is weakened")
	var late := _fixture.add_enemy("grunt", E.TORCH, Vector3(3, 0, 0))
	check_near(late.combatant.stats.value(Stat.Id.WOUNDED_DAMAGE), 0.175, "a neighbour who joins later")
	battle.compass.push(E.VEIL, 0.8, Faction.Id.PLAYER)
	check_near(fang.combatant.stats.value(Stat.Id.WOUNDED_DAMAGE), 0.0, "law ends with the regime")
