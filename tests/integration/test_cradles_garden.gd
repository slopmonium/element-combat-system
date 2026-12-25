extends TestCase
## The Cradle's land in the Commons: its tree, its circle and its fence.

const E := Emblem.Id

var _commons: PlaceFixture


func after_each() -> void:
	if _commons:
		_commons.close()


func _open(with_foes := false) -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	_place().warden.set_physics_process(with_foes)


func _place() -> Commons:
	return _commons.game.place as Commons


func _on(across: float, out: float) -> Vector3:
	return CommonsStonework.on_ground(CommonsPlan.spot(E.CRADLE, across, out))


func _camp(index: int) -> Camp:
	return _place().occupation.camps().filter(func(camp: Camp) -> bool: return camp.emblem == E.CRADLE)[index]


func _actor(camp: Camp, index: int) -> Actor:
	return camp.left[index].brain.actor


func _is_calm(camp: Camp) -> bool:
	return camp.left.all(func(who: Inhabitant) -> bool: return who.brain and who.brain.actor.combatant.calm)


func _strike(actor: Actor, amount: float) -> void:
	_commons.game.battle.dealer.deal(_commons.walker.combatant, actor.combatant, amount, HitReport.Kind.HIT)


func test_in_and_out_of_the_tree_by_every_door() -> void:
	await _open()
	var tree_place := HearthTree.place()
	for door: Array in [[0.0, 2.6], [112.0, 2.9], [-104.0, 2.9], [176.0, 2.6]]:
		var way := Vector3(sin(deg_to_rad(door[0])), 0, cos(deg_to_rad(door[0])))
		var outside := tree_place * (way * 11.0)
		var ways: Array[Vector3] = [Ground.under(_place(), outside + Vector3.UP), Ground.under(_place(), tree_place * (way * 7.0) + Vector3.UP), Ground.under(_place(), tree_place * (way * 4.6) + Vector3.UP)]
		check_equal(await _commons.walk(ways), "", "in at %d" % door[0])
		ways.reverse()
		check_equal(await _commons.walk(ways), "", "out at %d" % door[0])


func test_the_whole_team_recovers_beside_the_fire() -> void:
	await _open()
	var members := _commons.game.team.members
	for member in members:
		member.combatant.health.take(member.combatant.health.maximum * 0.5)
	members[2].combatant.health.take(INF)
	var felt := [0]
	_place().hearth.refuge.soothed.connect(func(_at: Vector3) -> void: felt[0] += 1)
	await _commons.put(HearthTree.place() * Vector3(0, 0.2, 14))
	await _commons.pass_time(1.0)
	check_near(members[0].combatant.health.ratio(), 0.5, "not outside", 0.01)
	await _commons.put(HearthTree.place() * Vector3(0, 0.2, 4.6))
	await _commons.pass_time(2.0)
	check_near(members[0].combatant.health.ratio(), 0.5 + 2.1 * Refuge.MENDING, "who stands there", 0.03)
	check_near(members[1].combatant.health.ratio(), members[0].combatant.health.ratio(), "and who waits", 0.01)
	check(not members[2].combatant.is_alive(), "but whoever fell stays down")
	check(felt[0] >= 1, "one feels it")
	await _commons.pass_time(5.5)
	check_near(members[0].combatant.health.ratio(), 1.0, "all of it", 0.001)
	felt[0] = 0
	await _commons.pass_time(2.0)
	check_equal(felt[0], 0, "then it is over")


func test_foes_turn_back_at_the_roots() -> void:
	await _open(true)
	var circle := _camp(0)
	await _commons.put(_on(32.0, 96.5))
	await _commons.pass_time(3.0)
	check(not _is_calm(circle), "they are after somebody")
	var middle := HearthTree.place().origin
	var foe := _actor(circle, 1)
	foe.global_position = middle + (_on(32.0, 106.0) - middle).normalized() * 13.0 + Vector3.UP
	await _commons.put(HearthTree.place() * Vector3(0, 0.2, 4.6))
	await _commons.pass_time(4.5) # whatever they began, they finish
	check(_is_calm(circle), "nobody follows into the hall")
	check(CombatantRegistry.flat_distance(foe.global_position, middle) > HearthTree.PEACE - 1.0, "nor sets a foot in it")


## Waits until the circle is there, with everybody where they live.
func _come_to_the_circle() -> Camp:
	await _open(true)
	var circle := _camp(0)
	await _commons.put(_on(32.0, 84.0))
	await _commons.pass_time(3.0)
	check_equal(circle.count_out(), 5, "all of them are there")
	check(_is_calm(circle), "nobody minds from here")
	return circle


func _tied(camp: Camp) -> int:
	return camp.left.filter(func(who: Inhabitant) -> bool: return who.brain.actor.combatant.ward.is_up).size()


func test_one_holds_all_the_others_until_a_thread_is_cut() -> void:
	var circle := await _come_to_the_circle()
	check_equal(_tied(circle), 4, "everybody but the keeper is tied")
	var keeper := _actor(circle, 0)
	var kin := _actor(circle, 3)
	var before := kin.combatant.health.current
	var blow := HitDefinition.new()
	_commons.game.battle.hits.land(_commons.walker.combatant, kin.combatant, blow, kin.global_position + Vector3.FORWARD)
	var held := before - kin.combatant.health.current
	for actor: Actor in [keeper, kin]:
		actor.set_physics_process(false) # they stay where they are
	var between := keeper.global_position.lerp(kin.global_position, 0.5)
	await _commons.put(between + Vector3.UP * 0.1)
	check(not kin.combatant.ward.is_up, "whoever walks through cuts it")
	before = kin.combatant.health.current
	_commons.game.battle.hits.land(_commons.walker.combatant, kin.combatant, blow, kin.global_position + Vector3.FORWARD)
	check(before - kin.combatant.health.current > held * 2.5, "then blows count")
	await _commons.put(_on(32.0, 84.0))
	await _commons.pass_time(KinThread.CUT_FOR + 0.5)
	check(kin.combatant.ward.is_up, "a new one is spun after a while")


func test_a_blow_cuts_a_thread_only_between_the_two() -> void:
	var circle := await _come_to_the_circle()
	var keeper := _actor(circle, 0)
	var kin := _actor(circle, 1)
	for who in circle.left:
		who.brain.actor.set_physics_process(false)
		who.brain.set_physics_process(false)
	kin.global_position = keeper.global_position + (kin.global_position - keeper.global_position).normalized() * 6.0
	await _commons.pass_time(0.1)
	var way := (kin.global_position - keeper.global_position).normalized()
	var blow := HitDefinition.new()
	blow.reach = 2.0
	await _commons.put(kin.global_position + way * 1.4)
	_commons.game.battle.swing(_commons.walker.combatant, blow, -way)
	check(kin.combatant.ward.is_up, "not from outside")
	var aside := way.cross(Vector3.UP)
	await _commons.put(keeper.global_position + way * 2.4 + aside * 1.6)
	check(kin.combatant.ward.is_up, "nor by standing beside it")
	_commons.game.battle.swing(_commons.walker.combatant, blow, -aside)
	check(not kin.combatant.ward.is_up, "but across it")


func test_everybody_stands_alone_once_the_keeper_reels() -> void:
	var circle := await _come_to_the_circle()
	_actor(circle, 0).stagger()
	await _commons.pass_time(0.1)
	check_equal(_tied(circle), 0, "all threads are cut")
	await _commons.pass_time(KinThread.CUT_FOR + 2.5)
	check_equal(_tied(circle), 4, "until the keeper is back at it")
	_actor(circle, 0).combatant.health.take(99999.0)
	await _commons.pass_time(0.2)
	check_equal(_tied(circle), 0, "for good without a keeper")


func test_the_keeper_never_leaves_the_middle() -> void:
	var circle := await _come_to_the_circle()
	var keeper := _actor(circle, 0)
	var stood := keeper.global_position
	await _commons.put(_on(32.0, 97.5))
	await _commons.pass_time(6.0)
	check(not _is_calm(circle), "they fight")
	check(CombatantRegistry.flat_distance(keeper.global_position, stood) < 1.2, "the keeper stays")


## In front of the fence, where the guards only look.
func _come_to_the_fence() -> Camp:
	await _open(true)
	var fence := _camp(1)
	await _commons.put(_on(-47.3, 149.5))
	await _commons.pass_time(3.0)
	check_equal(fence.count_out(), 5, "all of them are there")
	check(_is_calm(fence), "nobody minds")
	return fence


func test_guards_duck_and_recover_instead_of_coming_out() -> void:
	var fence := await _come_to_the_fence()
	var guard := _actor(fence, 1)
	_strike(guard, guard.combatant.health.maximum * 0.3)
	await _commons.pass_time(0.4)
	check(_is_calm(fence), "nobody comes out")
	check(fence.left.all(func(who: Inhabitant) -> bool: return who.brain.actor.combatant.ward.is_up), "all of them duck")
	check_equal(guard.abilities.current.ability.id, &"duck", "and look like it")
	check(guard.combatant.ward.covers(guard.global_position, _commons.walker.global_position), "behind the fence")
	await _commons.pass_time(2.0)
	check_near(guard.combatant.health.ratio(), 0.7, "still hurt", 0.02)
	await _commons.pass_time(5.0)
	check(guard.combatant.health.ratio() > 0.95, "recovered")
	check(not guard.combatant.ward.is_up, "and up again")


func test_guards_fight_inside_and_let_go_of_whoever_leaves() -> void:
	var fence := await _come_to_the_fence()
	await _commons.put(_on(-44.0, 155.5))
	await _commons.pass_time(1.0)
	check(fence.left.all(func(who: Inhabitant) -> bool: return not who.brain.actor.combatant.calm), "all of them at once")
	await _commons.put(_on(-44.0, 147.0))
	for look in 12:
		await _commons.pass_time(0.5)
		for who in fence.left:
			var at := who.brain.actor.global_position
			check(CommonsPlan.within(E.CRADLE, Vector2(at.x, at.z)).y > 152.0, "nobody steps out")
	check(_is_calm(fence), "they give up")


func test_no_lunge_carries_a_guard_through_the_gate() -> void:
	var fence := await _come_to_the_fence()
	await _commons.put(_on(-44.0, 147.0))
	var out := _on(-44.0, 147.0) - _on(-44.0, 155.0)
	for who in fence.left:
		who.brain.set_physics_process(false)
		who.brain.actor.abilities.interrupt()
		who.brain.actor.global_position = _on(-58.0 + 3.0 * fence.left.find(who), 166.0) + Vector3.UP * 0.1 # out of each other's way
	for who in fence.left:
		var guard := who.brain.actor
		for attack in (guard.definition as EnemyDefinition).attacks:
			guard.global_position = _on(-44.0, 153.6) + Vector3.UP * 0.1
			guard.cooldowns.clear()
			guard.use(attack.ability, out)
			await _commons.pass_time(attack.ability.duration + 0.1)
			var at := guard.global_position
			check(CommonsPlan.within(E.CRADLE, Vector2(at.x, at.z)).y > 152.9, "%s ends at %.1f" % [attack.ability.id, CommonsPlan.within(E.CRADLE, Vector2(at.x, at.z)).y])
		guard.global_position = _on(-30.0 + 2.0 * fence.left.find(who), 166.0) + Vector3.UP * 0.1


func test_over_the_fence_through_the_gate_and_around_the_end() -> void:
	await _open()
	check_equal(await _commons.walk([_on(-44.0, 148.0), _on(-44.0, 152.5), _on(-44.0, 155.0)] as Array[Vector3]), "", "through the gate")
	check_equal(await _commons.walk([_on(-26.0, 149.0), _on(-26.0, 156.0)] as Array[Vector3]), "", "around the end")
	await _commons.walk([_on(-38.0, 149.0), _on(-38.0, 151.4)] as Array[Vector3])
	var out := Emblem.direction(E.CRADLE)
	_commons.walker.jump()
	for frame in 55:
		_commons.walker.walk(Vector3(out.x, 0, out.y))
		_commons.walker.climb(Vector3(out.x, 0, out.y))
		await tree.physics_frame
	check(CommonsPlan.within(E.CRADLE, Vector2(_commons.walker.global_position.x, _commons.walker.global_position.z)).y > 153.5, "over it")


func test_one_card_at_the_table_cannot_be_read() -> void:
	check_equal(LaidTable.NAMES.size(), 20, "laid for twenty")
	check_equal(LaidTable.NAMES.count(""), 1, "one is missing")
	check_equal(LaidTable.NAMES[LaidTable.MISSING], "", "where the chair is tipped over")
	await _open()
	var seat := LaidTable.place() * LaidTable._seat(LaidTable.MISSING) * Vector3(1.0, 0, 1.2)
	check_equal(await _commons.walk([_on(-28.0, 107.0), Ground.under(_place(), seat + Vector3.UP)] as Array[Vector3]), "", "one gets there")
	var read := _place().get_node(^"LaidTable").find_children("*", "Inscription", true, false)[0] as Inscription
	check(_commons.walker.global_position.distance_to(read.global_position) < read.reach, "near enough to read it")
