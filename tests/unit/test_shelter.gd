extends TestCase
## What a shelter keeps off, and what gets past it.

var _battle: Battle


func after_each() -> void:
	_battle.free()


func _fighter(side: Faction.Id, at: Vector3) -> Combatant:
	var body := Node3D.new()
	body.position = at
	var fighter := Combatant.new()
	fighter.faction = side
	fighter.emblem = Emblem.Id.TORCH if side == Faction.Id.PLAYER else Emblem.Id.CROWN
	fighter.setup(1000.0, 50.0)
	body.add_child(fighter)
	_battle.add_child(body)
	_battle.join(fighter)
	return fighter


func _open() -> void:
	_battle = Battle.new()
	tree.root.add_child(_battle)


func _blow() -> HitDefinition:
	var hit := HitDefinition.new()
	hit.poise_damage = 60.0
	hit.arc = 360.0
	hit.reach = 4.0
	hit.marks = true
	return hit


func test_it_covers_the_front_only() -> void:
	_open()
	var foe := _fighter(Faction.Id.ENEMY, Vector3.ZERO)
	var broken := [0]
	foe.poise_broken.connect(func() -> void: broken[0] += 1)
	foe.shelter.raise(Vector3.FORWARD)
	var before := _battle.swing(_fighter(Faction.Id.PLAYER, Vector3(0, 0, -2)), _blow(), Vector3.BACK)[0]
	check(before.sheltered, "kept off")
	check_equal(broken[0], 0, "keeps its balance")
	check(foe.marks.emblem == Emblem.Id.TORCH, "marked all the same")
	var behind := _battle.swing(_fighter(Faction.Id.PLAYER, Vector3(0, 0, 2)), _blow(), Vector3.FORWARD)[0]
	check(not behind.sheltered, "not from behind")
	check_near(before.amount, behind.amount * Shelter.SHARE, "damage", 0.01)
	check_equal(broken[0], 1, "loses its balance")


func test_nothing_is_kept_off_once_it_is_down() -> void:
	_open()
	var foe := _fighter(Faction.Id.ENEMY, Vector3.ZERO)
	var changes := []
	foe.shelter.changed.connect(func(is_up: bool) -> void: changes.append(is_up))
	foe.shelter.raise(Vector3.FORWARD)
	foe.shelter.raise(Vector3.FORWARD)
	foe.shelter.lower()
	check_equal(changes, [true, false], "says so once each")
	check(not foe.shelter.covers(Vector3.ZERO, Vector3(0, 0, -2)), "down")


func test_a_watch_lets_be_whoever_stays_in_front_of_its_border() -> void:
	_open()
	var watch := Watch.new()
	check(watch.minds(Vector3.ZERO), "without a border everybody counts")
	watch.draw_border(Vector3(0, 0, -10), Vector3.FORWARD)
	check(not watch.minds(Vector3(5, 0, -8)), "in front")
	check(watch.minds(Vector3(-30, 0, -11)), "beyond, however far aside")
	watch.alarm()
	check(watch.minds(Vector3(5, 0, -8)), "once they are alarmed")
	watch.calm_down()
	check(not watch.minds(Vector3(5, 0, -8)), "forgotten")
