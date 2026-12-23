extends TestCase
## The assembled game, played through the same input actions a person uses.

const E := Emblem.Id

var _sandbox: Sandbox


func after_each() -> void:
	for action: StringName in [&"attack", &"swap_1", &"swap_2", &"swap_3", &"skill", &"move_forward", &"dodge"]:
		Input.action_release(action)
	if _sandbox:
		_sandbox.free()
	tree.paused = false


func _begin() -> void:
	_sandbox = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	tree.root.add_child(_sandbox)
	_sandbox.spawner.clear()
	await _pass_time(0.3)


func _pass_time(seconds: float) -> void:
	for frame in ceili(seconds * Engine.physics_ticks_per_second):
		await tree.physics_frame


func _until(condition: Callable, limit := 30000) -> void:
	for frame in limit:
		if condition.call():
			return
		await tree.physics_frame


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _pass_time(0.05)
	Input.action_release(action)


func _spawn(id: String, emblem: Emblem.Id, offset: Vector3) -> Actor:
	var enemy := _sandbox.spawner.spawn(load("res://data/enemies/%s.tres" % id), emblem, Vector3.ZERO)
	enemy.get_node(^"Brain").set_physics_process(false)
	enemy.global_position = _sandbox.team.active.global_position + offset
	return enemy


func test_attack_button_hurts_the_nearest_enemy() -> void:
	await _begin()
	var enemy := _spawn("heavy", E.SWIFT, Vector3(0, 0, -2.5))
	await _tap(&"attack")
	await _pass_time(0.6)
	check(enemy.combatant.health.ratio() < 1.0, "it was hit")


func test_holding_attack_charges() -> void:
	await _begin()
	Input.action_press(&"attack")
	await _pass_time(0.5)
	var actor := _sandbox.team.active
	check(actor.abilities.is_busy(), "busy")
	check_equal(actor.abilities.current.ability.id if actor.abilities.is_busy() else &"", &"verity_charged", "charged attack")


func test_moving_follows_the_camera() -> void:
	await _begin()
	var before := _sandbox.team.active.global_position
	Input.action_press(&"move_forward")
	await _pass_time(0.5)
	check(_sandbox.team.active.global_position.z < before.z - 1.0, "moved away from the camera")


func test_fields_outlast_a_swap() -> void:
	await _begin()
	var enemy := _spawn("heavy", E.SWIFT, Vector3(0, 0, -3))
	await _tap(&"skill")
	await _pass_time(0.9)
	await _tap(&"swap_2")
	await _pass_time(0.2)
	check_equal(_sandbox.team.active.combatant.emblem, E.FANG, "swapped")
	enemy.combatant.marks.clear()
	await _pass_time(2.5)
	check_equal(enemy.combatant.marks.emblem, E.CROWN, "the banner still marks")


func test_swapping_during_the_gold_flash_parries() -> void:
	await _begin()
	var enemy := _spawn("grunt", E.SWIFT, Vector3(0, 0, -2.5))
	var attack := (enemy.definition as EnemyDefinition).attacks[0].ability
	enemy.use(attack, Vector3.BACK, _sandbox.team.active.combatant)
	await _pass_time(attack.parry_from + 0.05)
	await _tap(&"swap_2")
	check(enemy.is_helpless(), "attacker is staggered")
	check_equal(_sandbox.team.active.abilities.current.ability.id if _sandbox.team.active.abilities.is_busy() else &"", &"parry", "parry strike")
	await _pass_time(1.0)
	check_near(_sandbox.team.active.combatant.health.ratio(), 1.0, "nobody was hurt")


func test_a_late_swap_does_not_parry() -> void:
	await _begin()
	var enemy := _spawn("grunt", E.SWIFT, Vector3(0, 0, -2.5))
	await _tap(&"swap_2")
	check(not enemy.is_helpless(), "no attack, no parry")


func test_your_revolt_starts_a_chain_attack() -> void:
	await _begin()
	var enemy := _spawn("heavy", E.SWIFT, Vector3(0, 0, -5))
	var fielded := {}
	_sandbox.team.swapped.connect(func(_from: Actor, to: Actor) -> void: fielded[to] = true)
	var compass := _sandbox.battle.compass
	compass.push(E.CROWN, 0.7, Faction.Id.PLAYER)
	compass.push(E.TORCH, 0.7, Faction.Id.PLAYER)
	compass.push(E.TORCH, 0.7, Faction.Id.PLAYER)
	check(not _sandbox.controller.enabled, "input is taken over")
	# The slow-motion intro lasts a moment of real time, which is many frames here.
	await _until(func() -> bool: return _sandbox.controller.enabled)
	check(_sandbox.controller.enabled, "input is given back")
	check(fielded.size() >= 2, "the others joined in")
	check(enemy.combatant.health.ratio() < 0.9, "the enemy felt it")


func test_enemy_caused_changes_pay_nothing() -> void:
	await _begin()
	var enemy := _spawn("heavy", E.SWIFT, Vector3(0, 0, -3))
	_sandbox.battle.compass.push(E.SWIFT, 0.8, Faction.Id.ENEMY)
	await _pass_time(0.3)
	check_near(enemy.combatant.health.ratio(), 1.0, "no shockwave")


func _touch(at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	tree.root.push_input(event, true)


func test_tapping_a_portrait_swaps() -> void:
	await _begin()
	var portrait: PartySlot = _sandbox.hud.party.get_child(1)
	var at := portrait.get_global_rect().get_center()
	_touch(at, true)
	await tree.process_frame
	_touch(at, false)
	await _pass_time(0.2)
	check_equal(_sandbox.team.active, _sandbox.team.members[1], "the second member is out")


func test_menu_pauses_and_changes_the_team() -> void:
	await _begin()
	_sandbox.hud.menu.open()
	check(tree.paused, "paused")
	var others: Array[CharacterDefinition] = Roster.all().filter(func(character: CharacterDefinition) -> bool:
		return character.emblem in [E.CRADLE, E.TORCH, E.SWIFT])
	_sandbox.hud.menu.team_page.team_chosen.emit(others)
	check(not tree.paused, "resumed")
	await _pass_time(0.2)
	check_equal(_sandbox.team.members.size(), 3, "three members")
	check_equal(_sandbox.team.active.combatant.emblem, E.CRADLE, "new leader")


func test_team_gets_back_up_after_a_wipe() -> void:
	await _begin()
	for member in _sandbox.team.members:
		member.combatant.health.take(99999.0)
	await _pass_time(3.2)
	check(_sandbox.team.active.combatant.is_alive(), "alive again")


## Leaves the enemies to themselves to catch errors in the AI.
func test_a_fight_runs_on_its_own() -> void:
	await _begin()
	for id: String in ["grunt", "caster", "heavy"]:
		for emblem: Emblem.Id in [E.CROWN, E.TORCH]:
			_sandbox.spawner.spawn(load("res://data/enemies/%s.tres" % id), emblem, Vector3.ZERO)
	var hurt := [false]
	_sandbox.battle.dealer.dealt.connect(func(report: HitReport) -> void:
		if report.victim.faction == Faction.Id.PLAYER:
			hurt[0] = true)
	await _pass_time(20.0)
	check(hurt[0], "enemies attack the player")


func test_a_hit_freezes_the_world_for_a_moment() -> void:
	await _begin()
	var enemy := _spawn("grunt", E.FANG, Vector3(0, 0, -1.6))
	var player := _sandbox.team.active.combatant
	_sandbox.battle.dealer.deal(player, enemy.combatant, 5.0, HitReport.Kind.HIT)
	check(Engine.time_scale < 0.1, "frozen")
	OS.delay_msec(ceili(ImpactFeel.FREEZE_LIGHT * 1000.0) + 10)
	await tree.process_frame
	await tree.process_frame
	check_equal(Engine.time_scale, 1.0, "and over at once")
	_sandbox.battle.dealer.deal(player, enemy.combatant, 5.0, HitReport.Kind.HIT)
	check_equal(Engine.time_scale, 1.0, "a flurry freezes it only once")
