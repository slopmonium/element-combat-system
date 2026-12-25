extends TestCase
## Places of peace, shelters that somebody else holds up, and borders that nobody crosses.

const F := Faction.Id

var _battle: Battle


func after_each() -> void:
	_battle.free()


func _fighter(side: F, at: Vector3) -> Combatant:
	var body := Node3D.new()
	body.position = at
	var fighter := Combatant.new()
	fighter.faction = side
	fighter.emblem = Emblem.Id.TORCH if side == F.PLAYER else Emblem.Id.CRADLE
	fighter.setup(1000.0, 50.0)
	body.add_child(fighter)
	_battle.add_child(body)
	_battle.join(fighter)
	return fighter


func _blow() -> HitDefinition:
	var hit := HitDefinition.new()
	hit.arc = 360.0
	hit.reach = 6.0
	hit.marks = true
	return hit


func _open() -> void:
	_battle = Battle.new()
	tree.root.add_child(_battle)


func test_nobody_is_hurt_in_a_truce_nor_out_of_it() -> void:
	_open()
	var hero := _fighter(F.PLAYER, Vector3.ZERO)
	var foe := _fighter(F.ENEMY, Vector3(4, 0, 0))
	_battle.truce.hold_at(Vector3.ZERO, 3.0)
	check_equal(_battle.swing(foe, _blow(), Vector3.LEFT).size(), 0, "from outside")
	check_equal(_battle.swing(hero, _blow(), Vector3.RIGHT).size(), 0, "from inside")
	check(hero.marks.emblem == Emblem.Id.NONE and foe.marks.emblem == Emblem.Id.NONE, "nobody is marked")
	check(_battle.dealer.deal(foe, hero, 10.0, HitReport.Kind.BURN) == null, "fire is out")
	(hero.get_parent() as Node3D).position = Vector3(5, 0, 0)
	check_equal(_battle.swing(hero, _blow(), Vector3.LEFT).size(), 1, "but outside of it")


func test_a_shelter_that_somebody_holds_covers_every_side() -> void:
	_open()
	var keeper := _fighter(F.ENEMY, Vector3(30, 0, 0))
	var kin := _fighter(F.ENEMY, Vector3.ZERO)
	kin.shelter.surround(keeper)
	for side: Vector3 in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
		check(kin.shelter.covers(Vector3.ZERO, side), "from %s" % side)
	kin.shelter.lower()
	check(not kin.shelter.covers(Vector3.ZERO, Vector3.FORWARD), "until it is let go")
	kin.shelter.raise(Vector3.FORWARD)
	check(not kin.shelter.covers(Vector3.ZERO, Vector3.BACK), "and one's own has a front again")


func test_some_never_cross_their_border() -> void:
	_open()
	var watch := Watch.new()
	watch.draw_border(Vector3.ZERO, Vector3.FORWARD, true)
	watch.alarm()
	check(not watch.minds(Vector3(0, 0, 2)), "even alarmed they mind nobody in front")
	check(watch.gives_up_on(Vector3(0, 0, 2)), "and give up on whoever went back there")
	check(watch.minds(Vector3(0, 0, -2)) and not watch.gives_up_on(Vector3(0, 0, -2)), "behind it they do")
	check(watch.forbids(Vector3(0, 0, 1)) and not watch.forbids(Vector3(0, 0, -3)), "they stay behind")
	check_equal(watch.front(), Vector3.BACK, "and look over it")
