extends TestCase
## Things that are no fighters, but notice blows.

const F := Faction.Id

var _battle: Battle


func after_each() -> void:
	_battle.free()


func _fighter(side: Faction.Id) -> Combatant:
	var body := Node3D.new()
	var fighter := Combatant.new()
	fighter.faction = side
	fighter.setup(100.0, 100.0)
	body.add_child(fighter)
	_battle.add_child(body)
	return fighter


func _put(strikable: Strikable, at: Vector3) -> Array:
	strikable.position = at
	_battle.add_child(strikable)
	strikable.watch(_battle)
	var blows := []
	strikable.struck.connect(func(hit: HitDefinition) -> void: blows.append(hit))
	return blows


func _hit(poise: float) -> HitDefinition:
	var hit := HitDefinition.new()
	hit.poise_damage = poise
	return hit


func _open() -> void:
	_battle = Battle.new()
	tree.root.add_child(_battle)


func test_only_the_team_strikes_it_and_only_within_reach() -> void:
	_open()
	var blows := _put(Strikable.new(), Vector3(0, 0, -3.0))
	_battle.swing(_fighter(F.ENEMY), _hit(5.0), Vector3.FORWARD)
	check_equal(blows.size(), 0, "a foe does not count")
	var hero := _fighter(F.PLAYER)
	_battle.swing(hero, _hit(5.0), Vector3.BACK)
	check_equal(blows.size(), 0, "the other way")
	_battle.swing(hero, _hit(5.0), Vector3.FORWARD)
	check_equal(blows.size(), 1, "struck")


func test_a_shot_strikes_it_and_ends_there() -> void:
	_open()
	var blows := _put(Strikable.new(), Vector3(0, 1, -5.0))
	var shot := ProjectileDefinition.new()
	shot.hit = _hit(8.0)
	shot.speed = 20.0
	shot.lifetime = 2.0
	_battle.shoot(_fighter(F.PLAYER), shot, Vector3.UP, Vector3.FORWARD, null)
	for frame in 40:
		await tree.physics_frame
	check_equal(blows, [shot.hit], "once")
	check(_battle.get_children().all(func(child: Node) -> bool: return child is not Projectile), "the shot is gone")


func test_it_breaks_once_after_enough() -> void:
	_open()
	var thing := Breakable.new(Strikable.Stuff.WOOD, 1.0, 100.0)
	var blows := _put(thing, Vector3(0, 0, -2.0))
	var broken := [0]
	thing.broke.connect(func() -> void: broken[0] += 1)
	var hero := _fighter(F.PLAYER)
	_battle.swing(hero, _hit(60.0), Vector3.FORWARD)
	check(thing.available, "still stands")
	for blow in 3:
		_battle.swing(hero, _hit(60.0), Vector3.FORWARD)
	check_equal(broken[0], 1, "broke")
	check_equal(blows.size(), 2, "nothing left to strike")
