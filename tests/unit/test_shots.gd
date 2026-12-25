extends TestCase
## What becomes of a shot whose shooter is taken out of the world.

var _battle: Battle


func after_each() -> void:
	_battle.free()


func test_a_shot_ends_with_its_shooter() -> void:
	_battle = Battle.new()
	tree.root.add_child(_battle)
	var body := Node3D.new()
	var shooter := Combatant.new()
	shooter.setup(100.0, 100.0)
	body.add_child(shooter)
	_battle.add_child(body)
	_battle.join(shooter)
	var kind := ProjectileDefinition.new()
	kind.hit = HitDefinition.new()
	kind.lifetime = 50.0
	_battle.shoot(shooter, kind, Vector3.UP, Vector3.FORWARD, null)
	var flying := func() -> int: return _battle.find_children("*", "Projectile", true, false).size()
	await tree.physics_frame
	check_equal(flying.call(), 1, "it flies")
	_battle.leave(shooter)
	body.free()
	for frame in 3:
		await tree.physics_frame
	check_equal(flying.call(), 0, "it is gone")
