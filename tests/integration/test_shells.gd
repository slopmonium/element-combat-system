extends TestCase
## Those of the Roots who carry something hard around themselves: it breaks first, and then somebody else
## comes out of it.

const E := Emblem.Id
const KINDS: Array[String] = ["oubliette", "doorward", "palimpsest"]

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null


func _definition(id: String) -> EnemyDefinition:
	return load("res://data/enemies/%s.tres" % id)


func _strike(victim: Actor, by: Actor, amount: float, from := Vector3.INF) -> HitReport:
	var hit := HitDefinition.new()
	hit.damage = amount / by.combatant.power
	hit.poise_damage = 0.0
	hit.knockback = 0.0
	return _fixture.battle.hits.land(by.combatant, victim.combatant, hit, from if from.is_finite() else by.global_position)


## Wears down the whole shell, from behind.
func _crack(victim: Actor) -> void:
	_fixture.battle.dealer.deal(null, victim.combatant, victim.combatant.shell.maximum * 2.0, HitReport.Kind.HIT)


func test_a_shell_takes_all_until_it_breaks() -> void:
	var shell := OuterShell.new(100.0, E.CROWN)
	var broken := [0]
	shell.broken.connect(func() -> void: broken[0] += 1)
	check_near(shell.wear(20.0, E.FANG), 20.0, "an ordinary blow")
	check_near(shell.wear(20.0, E.TORCH), 50.0, "its opposite is much harder on it")
	check_near(shell.ratio(), 0.3, "what is left")
	check_equal(broken[0], 0, "it holds")
	shell.wear(500.0, E.NONE)
	shell.wear(500.0, E.NONE)
	check_equal(broken[0], 1, "it breaks once")


func test_nobody_inside_is_hurt_before() -> void:
	_fixture = BattleFixture.create(tree)
	var jailer := _fixture.add_minded("oubliette", E.CROWN, Vector3.ZERO)
	var hero := _fixture.add_character("oma", Vector3(0, 0, -3))
	await _fixture.pass_time(0.1)
	var report := _strike(jailer, hero, 300.0)
	check(report.amount > 0.0 and jailer.combatant.shell.ratio() < 1.0, "the cage takes it")
	check_near(jailer.combatant.health.ratio(), 1.0, "and the prisoner nothing")


func test_somebody_else_comes_out() -> void:
	for id in KINDS:
		_fixture = BattleFixture.create(tree)
		var definition := _definition(id)
		var enemy := _fixture.add_minded(id, definition.emblem, Vector3.ZERO)
		_fixture.add_character("oma", Vector3(0, 0, -9)).protected = true
		await _fixture.pass_time(0.1)
		_crack(enemy)
		check(enemy.combatant.shell != null, "%s: not at once" % id)
		await _fixture.pass_time(0.1)
		check(enemy.abilities.is_busy() and enemy.abilities.current.ability == definition.shell.breaking_out, "%s breaks out" % id)
		await _fixture.pass_time(1.3)
		check(enemy.combatant.shell == null, "%s is out" % id)
		check_equal(enemy.definition, definition.shell.inside, "%s is somebody else" % id)
		check_equal(enemy.combatant.emblem, Emblem.opposite(definition.emblem), "%s holds the opposite" % id)
		check_near(enemy.combatant.health.ratio(), 1.0, "%s is unhurt" % id)
		check(not enemy.combatant.ward.is_up, "%s hides no longer" % id)
		var begun := [false]
		enemy.abilities.started.connect(func(use: AbilityUse) -> void:
			begun[0] = begun[0] or definition.shell.inside.attacks.any(func(attack: EnemyAttack) -> bool: return attack.ability == use.ability))
		await _fixture.pass_time(7.0)
		check(begun[0], "%s goes on fighting in its own way" % id)
		_fixture.free()
		_fixture = null


func test_nothing_keeps_it_in() -> void:
	_fixture = BattleFixture.create(tree)
	var enemy := _fixture.add_minded("oubliette", E.CROWN, Vector3.ZERO)
	_fixture.add_character("oma", Vector3(0, 0, -9))
	await _fixture.pass_time(0.1)
	enemy.stagger()
	_crack(enemy)
	await _fixture.pass_time(0.2)
	check(enemy.abilities.is_busy(), "it does not reel on")
	enemy.stagger()
	check(enemy.combatant.shell == null, "whoever is stopped on the way is out at once")
	check(enemy.combatant.is_alive(), "and alive")


func test_the_laws_of_the_other_side_hold_from_then_on() -> void:
	_fixture = BattleFixture.create(tree)
	var enemy := _fixture.add_minded("oubliette", E.CROWN, Vector3.ZERO)
	var believer := _fixture.add_enemy("grunt", E.TORCH, Vector3(5, 0, 0))
	_fixture.battle.compass.push(E.TORCH, 500.0, Faction.Id.ENEMY)
	check(_standing(enemy) != _standing(believer), "the ruler minds who is a torch")
	enemy.become(_definition("oubliette").shell.inside)
	check_equal(_standing(enemy), _standing(believer), "now both are")


func _standing(enemy: Actor) -> Array:
	return Stat.Id.values().map(func(stat: Stat.Id) -> float: return enemy.combatant.stats.value(stat))


func test_traps_crack_shells() -> void:
	_fixture = BattleFixture.create(tree)
	var enemy := _fixture.add_minded("doorward", E.CRADLE, Vector3.ZERO)
	Trap.hurt(_fixture.battle, enemy.combatant, 0.05)
	check_near(enemy.combatant.shell.ratio(), 1.0 - 0.05 * Trap.CRACKS, "a lot of it")
	Trap.swallow(_fixture.battle, enemy.combatant)
	check(not enemy.combatant.is_alive(), "nobody comes back from a pit")
	await _fixture.pass_time(0.2)
	check_equal(enemy.definition, _definition("doorward"), "and nobody comes out down there")


func test_a_door_stops_what_comes_from_the_front() -> void:
	_fixture = BattleFixture.create(tree)
	var guard := _fixture.add_minded("doorward", E.CRADLE, Vector3.ZERO)
	var hero := _fixture.add_character("rusk", Vector3(0, 0, -3))
	guard.motor.face_now(Vector3.FORWARD)
	await _fixture.pass_time(0.1)
	check(_strike(guard, hero, 100.0, Vector3(0, 0, -3)).warded, "from the front")
	check(not _strike(guard, hero, 100.0, Vector3(0, 0, 3)).warded, "but not from behind")
	guard.stagger()
	await _fixture.pass_time(0.1)
	check(not _strike(guard, hero, 100.0, Vector3(0, 0, -3)).warded, "nor while it reels")


func test_a_doorward_turns_slowly_and_strikes_only_where_it_looks() -> void:
	_fixture = BattleFixture.create(tree)
	var guard := _fixture.add_minded("doorward", E.CRADLE, Vector3.ZERO)
	var hero := _fixture.add_character("rusk", Vector3(0, 0, 2.2))
	hero.protected = true
	guard.motor.face_now(Vector3.FORWARD)
	var looked := [1.0]
	guard.abilities.started.connect(func(use: AbilityUse) -> void: looked[0] = minf(looked[0], use.aim.dot(-guard.global_basis.z)))
	await _fixture.pass_time(0.25)
	check(-guard.global_basis.z.dot(Vector3.BACK) < 0.3, "one gets behind it")
	await _fixture.pass_time(6.0)
	check(looked[0] > 0.98, "its blows go where its door is (%.2f)" % looked[0])
	check(-guard.global_basis.z.dot(guard.global_position.direction_to(hero.global_position)) > 0.9, "it comes around in the end")


func test_a_leaver_strikes_in_passing() -> void:
	_fixture = BattleFixture.create(tree)
	var inside := _definition("doorward").shell.inside
	var dash := inside.abilities().filter(func(ability: AbilityDefinition) -> bool: return ability.id == &"leaver_dash")[0] as AbilityDefinition
	var enemy := _fixture.add_enemy("doorward", E.CRADLE, Vector3.ZERO)
	var hero := _fixture.add_character("oma", Vector3(0, 0, -5))
	enemy.become(inside)
	await _fixture.pass_time(0.1)
	enemy.use(dash, Vector3.FORWARD, hero.combatant)
	await _fixture.pass_time(1.4)
	check(hero.combatant.health.ratio() < 1.0, "it strikes")
	check(enemy.global_position.z < -7.0, "and is past (%.1f)" % enemy.global_position.z)


func test_a_palimpsest_goes_for_the_noise_and_not_for_whoever_made_it() -> void:
	_fixture = BattleFixture.create(tree)
	var hero := _fixture.add_character("oma", Vector3(0, 0, -8))
	hero.protected = true
	await _fixture.pass_time(0.2) # or it hears them come down
	var beast := _fixture.add_minded("palimpsest", E.VEIL, Vector3.ZERO)
	await _fixture.pass_time(2.0)
	check(not beast.abilities.is_busy() and beast.global_position.length() < 0.5, "it does not hear whoever stands still")
	hero.use((hero.definition as CharacterDefinition).combo[0], Vector3.BACK)
	await _fixture.pass_time(0.3)
	check(beast.abilities.is_busy(), "but whoever strikes")
	hero.global_position = Vector3(8, 0, 0)
	await _fixture.pass_time(2.2)
	check(beast.global_position.z < -7.0 and absf(beast.global_position.x) < 1.0, "it runs where the noise was (%s)" % beast.global_position)


func test_a_wall_dazes_a_palimpsest() -> void:
	_fixture = BattleFixture.create(tree)
	var wall := StaticBody3D.new()
	var solid := CollisionShape3D.new()
	solid.shape = BoxShape3D.new()
	(solid.shape as BoxShape3D).size = Vector3(10, 4, 1)
	wall.add_child(solid)
	wall.position = Vector3(0, 2, -8)
	_fixture.add_child(wall)
	var beast := _fixture.add_minded("palimpsest", E.VEIL, Vector3.ZERO)
	var hero := _fixture.add_character("oma", Vector3(0, 0, -6.5))
	hero.protected = true
	await _fixture.pass_time(0.7)
	hero.use((hero.definition as CharacterDefinition).combo[0], Vector3.BACK)
	await _fixture.pass_time(0.3)
	hero.global_position = Vector3(9, 0, 6)
	await _fixture.pass_time(1.8)
	check(beast.is_helpless(), "whoever has it run into a wall gets time")


func test_the_shell_flies_off_and_the_figure_moves_without_it() -> void:
	for id in KINDS:
		_fixture = BattleFixture.create(tree)
		var enemy := _fixture.add_enemy(id, _definition(id).emblem, Vector3.ZERO)
		await _fixture.pass_time(0.1)
		var visual := ActorVisual.of(enemy) as SculptedVisual
		var shell := visual.find_children("*", "MeshInstance3D", true, false).filter(SculptedShell.is_shell)[0] as MeshInstance3D
		check(shell.visible, "%s wears it" % id)
		enemy.become(_definition(id).shell.inside)
		check(not shell.visible, "%s has lost it" % id)
		var pieces := visual.get_children().filter(func(child: Node) -> bool: return child is LoosePiece)
		check(pieces.size() >= 3 and pieces.size() <= ShellPieces.MOST, "%s: %d pieces" % [id, pieces.size()])
		for piece: LoosePiece in pieces:
			check(piece.global_position.y > 0.0 and piece.global_position.length() < 3.5, "%s: one sets out at %s" % [id, piece.global_position])
		check(visual._find(&"ready") == visual.moves().find(&"ready_bare"), "%s stands another way" % id)
		await _fixture.pass_time(3.0)
		for piece in pieces:
			check(is_instance_valid(piece) and (piece as LoosePiece).global_position.y < 0.6, "%s: all of them come to rest" % id)
		_fixture.free()
		_fixture = null
