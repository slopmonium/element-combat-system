extends TestCase
## Strikes that go on for a while, and what the Behemoth does with them.

const BREATH := 2
const CHARGE := 3

var _fixture: BattleFixture


func after_each() -> void:
	_fixture.free()


func _begin() -> void:
	if _fixture:
		_fixture.free()
	_fixture = BattleFixture.create(tree)


func _behemoth(emblem := Emblem.Id.CROWN) -> Actor:
	return _fixture.add_enemy("behemoth", emblem, Vector3.ZERO)


## Uses one of its attacks straight ahead.
func _attack(beast: Actor, index: int, target: Actor = null) -> AbilityDefinition:
	var ability := (beast.definition as EnemyDefinition).attacks[index].ability
	beast.use(ability, Vector3.FORWARD, target.combatant if target else null)
	return ability


## Someone who stands in its breath until it is over, and does not fall from it.
func _breathed_on(emblem: Emblem.Id) -> Actor:
	_begin()
	var beast := _behemoth(emblem)
	var victim := _fixture.add_character("oma", Vector3(0, 0, -5))
	await _fixture.pass_time(0.1)
	_attack(beast, BREATH, victim)
	await _fixture.pass_time(2.3)
	return victim


func test_a_breath_sweeps_from_left_to_right() -> void:
	_begin()
	var beast := _behemoth()
	var left := _fixture.add_character("oma", Vector3(-4, 0, -4))
	var right := _fixture.add_character("ember", Vector3(4, 0, -4))
	var behind := _fixture.add_character("rusk", Vector3(0, 0, 4))
	await _fixture.pass_time(0.1)
	_attack(beast, BREATH)
	await _fixture.pass_time(1.2)
	check(left.combatant.health.ratio() == 1.0, "nobody is hurt before it begins")
	await _fixture.pass_time(0.5)
	check(left.combatant.health.ratio() < 1.0, "it begins at its left")
	check(right.combatant.health.ratio() == 1.0, "not at its right")
	await _fixture.pass_time(1.3)
	check(right.combatant.health.ratio() < 1.0, "and ends at its right")
	check(left.combatant.marks.emblem != Emblem.Id.NONE, "it marks")
	check(behind.combatant.health.ratio() == 1.0, "behind it one is safe")


func test_a_breath_ends_with_whatever_stops_the_beast() -> void:
	_begin()
	var beast := _behemoth()
	_attack(beast, BREATH)
	await _fixture.pass_time(1.5)
	check(_onslaughts() == 1, "it breathes")
	beast.stagger(1.0)
	await _fixture.pass_time(0.1)
	check(_onslaughts() == 0, "it stops")


func test_each_emblem_does_something_else() -> void:
	for pair: Array in [[Emblem.Id.CROWN, &"leashed"], [Emblem.Id.FANG, &"bleeding"], [Emblem.Id.SWIFT, &"becalmed"], [Emblem.Id.VEIL, &"clouded"]]:
		var victim := await _breathed_on(pair[0])
		check(victim.combatant.statuses.has(pair[1]), "%s leaves %s" % [Emblem.Id.find_key(pair[0]), pair[1]])


func test_cradle_shields_the_beast_and_its_side() -> void:
	_begin()
	var beast := _behemoth(Emblem.Id.CRADLE)
	var friend := _fixture.add_enemy("grunt", Emblem.Id.CRADLE, Vector3(5, 0, 3))
	_attack(beast, BREATH)
	await _fixture.pass_time(1.5)
	check(beast.combatant.health.shield > 0.0, "itself")
	check(friend.combatant.health.shield > 0.0, "and a friend nearby")


func test_torch_leaves_burning_ground_but_never_piles_it_up() -> void:
	_begin()
	var beast := _behemoth(Emblem.Id.TORCH)
	_attack(beast, BREATH)
	await _fixture.pass_time(3.1)
	var fields := _fixture.battle.get_children().filter(func(child: Node) -> bool: return child is LingeringField)
	check(fields.size() >= 4 and fields.size() <= 9, "%d patches burn" % fields.size())
	var victim := _fixture.add_character("oma", (fields[0] as LingeringField).global_position)
	await _fixture.pass_time(0.8)
	check(victim.combatant.health.ratio() < 1.0, "and hurt")


func test_a_charge_runs_through_everyone_and_strikes_each_once() -> void:
	_begin()
	var beast := _behemoth()
	var first := _fixture.add_character("oma", Vector3(0, 0, -5))
	var second := _fixture.add_character("rusk", Vector3(0.4, 0, -10))
	var aside := _fixture.add_character("ember", Vector3(5, 0, -7))
	var blows := {first.combatant: 0, second.combatant: 0, aside.combatant: 0}
	_fixture.battle.dealer.dealt.connect(func(report: HitReport) -> void:
		if report.kind == HitReport.Kind.HIT:
			blows[report.victim] += 1)
	await _fixture.pass_time(0.1)
	_attack(beast, CHARGE)
	await _fixture.pass_time(2.9)
	check(blows[first.combatant] == 1 and blows[second.combatant] == 1, "each of them once")
	check(blows[aside.combatant] == 0, "whoever steps aside is safe")
	check(beast.global_position.z < -12.0, "nobody holds it up, it got to %.1f" % beast.global_position.z)


func test_a_charge_into_a_wall_dazes_the_beast() -> void:
	_begin()
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(12, 6, 1)
	shape.shape = box
	wall.add_child(shape)
	_fixture.add_child(wall)
	wall.position = Vector3(0, 3, -8)
	var beast := _behemoth()
	var dazed := [false]
	beast.staggered.connect(func() -> void: dazed[0] = true)
	await _fixture.pass_time(0.1)
	_attack(beast, CHARGE)
	await _fixture.pass_time(2.5)
	check(dazed[0], "dazed")
	check(_onslaughts() == 0, "and it tramples nobody any more")


func test_the_ground_shows_what_will_be_struck() -> void:
	_begin()
	var attacks := (load("res://data/enemies/behemoth.tres") as EnemyDefinition).attacks
	var breath := attacks[BREATH].ability
	var fan := breath.cues[0].danger(breath)
	check(is_equal_approx(fan.length, 7.6) and is_equal_approx(fan.arc, 136.0), "all that the breath sweeps over")
	var charge := attacks[CHARGE].ability
	var lane := charge.cues[0].danger(charge)
	check(lane.arc == 0.0 and lane.length > charge.lunge_distance and lane.width > 3.0, "the way of the charge")
	check(attacks[0].ability.cues[0].danger(attacks[0].ability) == null, "an ordinary blow needs no warning")


## What one sees on the ground has to be what hurts: as wide, as long, and turned the same way.
func test_a_breath_is_seen_wherever_it_strikes() -> void:
	_begin()
	var beast := _behemoth()
	_attack(beast, BREATH)
	await _fixture.pass_time(1.7)
	var onslaught: Onslaught = _fixture.battle.get_children().filter(func(child: Node) -> bool: return child is Onslaught)[0]
	var look := BreathLook.new(onslaught)
	_fixture.add_child(look)
	var hit := onslaught.definition.hit
	for part: Fumes in [look._ground, look._stream]:
		var farthest := 0.0
		var widest := 0.0
		var highest := 0.0
		for point in (part.mesh as ArrayMesh).get_faces():
			var at := part.global_transform * point - onslaught.global_position
			highest = maxf(highest, at.y)
			at.y = 0.0
			farthest = maxf(farthest, at.length())
			if at.length() > hit.reach - 0.02:
				widest = maxf(widest, rad_to_deg(at.angle_to(onslaught.forward())))
		check_near(farthest, hit.reach, "as far as it strikes", 0.02)
		check_near(widest, hit.arc / 2.0, "as wide as it strikes", 0.2)
		check(highest < look._visual.mouth().y - onslaught.global_position.y + 0.02, "it is flat and never rises above the mouth")


func test_marks_on_the_ground_go_when_the_blow_comes() -> void:
	_begin()
	var marks := DangerMarks.new()
	marks.battle = _fixture.battle
	_fixture.add_child(marks)
	var beast := _behemoth()
	_attack(beast, CHARGE)
	await _fixture.pass_time(0.5)
	check(marks.get_child_count() == 1, "a warning")
	beast.stagger(1.0)
	await _fixture.pass_time(0.5)
	check(marks.get_child_count() == 0, "gone with the attack")


func _onslaughts() -> int:
	return _fixture.battle.get_children().filter(func(child: Node) -> bool: return child is Onslaught and not child.is_queued_for_deletion()).size()
