extends TestCase
## The pack that Rusk calls: it comes, hunts whom the team hunts, stays for others, and leaves.

const WOLVES: PackDefinition = preload("res://data/packs/shadow_wolves.tres")

var _fixture: BattleFixture
var _rusk: Actor
var _bitten: Array[Combatant] = []


func after_each() -> void:
	_fixture.free()


func test_they_come_one_after_another_and_gather() -> void:
	await _set_up()
	var pack := _call()
	await _fixture.pass_time(WOLVES.gathering)
	check_equal(pack.hunters.size(), WOLVES.size, "all of them")
	for hunter in pack.hunters:
		check(hunter.body.presence > 0.0, "is there")
		check(hunter.body.place.distance_to(_rusk.global_position) < 5.0, "around her")


func test_they_hunt_whom_the_team_hit_last() -> void:
	await _set_up()
	var near := _stand("heavy", Vector3(0, 0, -3))
	var far := _stand("heavy", Vector3(7, 0, -4))
	_call()
	await _fixture.pass_time(WOLVES.gathering - 0.3)
	_strike(far, false)
	await _fixture.pass_time(3.8)
	check(_bitten.count(far) >= 3, "bites of whoever was hit: %d" % _bitten.count(far))
	check(not _bitten.has(near), "not whoever is nearer")


func test_a_heavy_blow_sets_all_of_them_on_its_victim() -> void:
	await _set_up()
	var foe := _stand("heavy", Vector3(0, 0, -4))
	var pack := _call()
	await _fixture.pass_time(WOLVES.gathering + 1.6)
	_bitten.clear()
	var pounces := [0]
	pack.pounced.connect(func() -> void: pounces[0] += 1)
	_strike(foe, true)
	_strike(foe, true)
	await _fixture.pass_time(0.5)
	check_equal(pounces[0], 1, "one pounce, however many blows")
	check(_bitten.size() >= 2, "several at once: %d" % _bitten.size())
	check_equal(foe.marks.emblem, _rusk.combatant.emblem, "they mark for her")


func test_every_bite_leaves_her_mark() -> void:
	await _set_up()
	check(WOLVES.bite.marks and WOLVES.pounce.marks, "whatever they do")
	var foe := _stand("heavy", Vector3(0, 0, -4))
	var reactions: Array[ReactionReport] = []
	_fixture.battle.reactions.reacted.connect(func(report: ReactionReport) -> void: reactions.append(report))
	_call()
	await _fixture.pass_time(WOLVES.gathering + 2.0)
	check(_bitten.has(foe), "bitten")
	check_equal(foe.marks.emblem, _rusk.combatant.emblem, "marked by a bite alone")
	foe.marks.clear()
	foe.marks.apply(Emblem.Id.TORCH)
	await _fixture.pass_time(2.5)
	check(not reactions.is_empty() and reactions[0].trigger == _rusk.combatant.emblem, "a bite sets off a reaction")


func test_they_stay_when_she_leaves_the_field() -> void:
	await _set_up()
	var foe := _stand("heavy", Vector3(0, 0, -4))
	var pack := _call()
	await _fixture.pass_time(WOLVES.gathering)
	_rusk.set_on_field(false)
	var ember := _fixture.add_character("ember", Vector3(1, 0, 0))
	_bitten.clear()
	await _fixture.pass_time(3.0)
	check(is_instance_valid(pack), "still there")
	check(_bitten.has(foe), "still hunting")
	check(pack.leader_at.distance_to(ember.global_position) < 0.5, "beside whoever took over")


func test_they_keep_up_with_a_runner() -> void:
	await _set_up()
	var pack := _call()
	await _fixture.pass_time(WOLVES.gathering)
	for step in 180:
		_rusk.walk(Vector3.FORWARD)
		await tree.physics_frame
	for hunter in pack.hunters:
		check(hunter.body.place.distance_to(_rusk.global_position) < 6.0, "is with her: %.1f" % hunter.body.place.distance_to(_rusk.global_position))


func test_they_leave_in_the_end() -> void:
	await _set_up()
	var short: PackDefinition = WOLVES.duplicate()
	short.duration = 1.2
	short.gathering = 0.6
	var pack := _call(short)
	await _fixture.pass_time(2.6)
	check(not is_instance_valid(pack), "gone")


func test_a_new_pack_sends_the_old_one_home() -> void:
	await _set_up()
	var first := _call()
	await _fixture.pass_time(0.6)
	var second := _call()
	await _fixture.pass_time(1.2)
	check(not is_instance_valid(first), "the first is gone")
	check(is_instance_valid(second), "the second stays")


func test_nobody_is_left_behind_a_wall() -> void:
	await _set_up()
	var wall := BoxShape3D.new()
	wall.size = Vector3(30, 4, 0.6)
	var collider := CollisionShape3D.new()
	collider.shape = wall
	var body := StaticBody3D.new()
	body.add_child(collider)
	_fixture.add_child(body)
	body.global_position = Vector3(0, 2, -6)
	var pack := _call()
	await _fixture.pass_time(WOLVES.gathering)
	_rusk.global_position = Vector3(0, 0, -12)
	await _fixture.pass_time(4.0)
	for hunter in pack.hunters:
		check(hunter.body.place.z < -6.3, "came around or anew: %.1f" % hunter.body.place.z)


func test_peaceful_creatures_are_left_alone() -> void:
	await _set_up()
	var foe := _stand("heavy", Vector3(0, 0, -4))
	foe.calm = true
	_call()
	await _fixture.pass_time(WOLVES.gathering + 2.5)
	check(_bitten.is_empty(), "nobody bitten")


func _set_up() -> void:
	_fixture = BattleFixture.create(tree)
	_rusk = _fixture.add_character("rusk", Vector3.ZERO)
	_bitten = []
	_fixture.battle.dealer.dealt.connect(func(report: HitReport) -> void:
		if report.kind == HitReport.Kind.PACK:
			_bitten.append(report.victim))
	await tree.physics_frame


func _call(definition := WOLVES) -> HuntingPack:
	_fixture.battle.call_pack(_rusk.combatant, definition, Vector3.FORWARD)
	return _fixture.battle.get_child(-1) as HuntingPack


## A foe that stands still.
func _stand(id: String, at: Vector3) -> Combatant:
	return _fixture.add_enemy(id, Emblem.Id.SWIFT, at).combatant


func _strike(foe: Combatant, heavy: bool) -> void:
	var hit := BattleFixture.touch()
	hit.heavy = heavy
	hit.marks = false
	_fixture.battle.hits.land(_rusk.combatant, foe, hit, _rusk.global_position)
