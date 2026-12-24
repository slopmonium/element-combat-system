extends TestCase

const E := Emblem.Id

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()


func _begin() -> Battle:
	_fixture = BattleFixture.create(tree)
	return _fixture.battle


func test_every_ability_plays_through() -> void:
	_begin()
	for character in Roster.all():
		var actor := _fixture.add_character(character.id, Vector3.ZERO)
		var target := _fixture.add_enemy("heavy", E.SWIFT, Vector3(0, 0, -2.4))
		for ability: AbilityDefinition in character.combo + [character.charged, character.skill, character.ultimate, character.dodge, character.parry]:
			var before := target.combatant.health.current
			target.global_position = actor.global_position + Vector3(0, 0, -2.4)
			actor.combatant.energy.gain(100.0)
			check(actor.can_use(ability), "%s can use %s" % [character.id, ability.id])
			actor.use(ability, Vector3.FORWARD, target.combatant)
			await _fixture.pass_time(ability.duration + 0.5)
			check(not actor.abilities.is_busy(), "%s finished" % ability.id)
			if ability != character.dodge:
				check(target.combatant.health.current < before, "%s hurt the target" % ability.id)
			target.combatant.health.restore()
		for leaving: Actor in [actor, target]:
			_fixture.battle.leave(leaving.combatant)
			leaving.queue_free()
		_fixture.battle.clear_leftovers()


func test_dodging_avoids_damage() -> void:
	var battle := _begin()
	var player := _fixture.add_character("rusk", Vector3.ZERO)
	var enemy := _fixture.add_enemy("grunt", E.SWIFT, Vector3(0, 0, 2))
	player.use((player.definition as CharacterDefinition).dodge, Vector3.FORWARD)
	await _fixture.pass_time(0.1)
	check(battle.hits.land(enemy.combatant, player.combatant, HitDefinition.new(), Vector3.ZERO) == null, "no damage")


func test_broken_poise_staggers_and_interrupts() -> void:
	var battle := _begin()
	var player := _fixture.add_character("verity", Vector3.ZERO)
	var enemy := _fixture.add_enemy("grunt", E.SWIFT, Vector3(0, 0, -2))
	enemy.use((enemy.definition as EnemyDefinition).rally, Vector3.BACK)
	await _fixture.pass_time(1.0)
	var hit := HitDefinition.new()
	hit.poise_damage = 500.0
	battle.hits.land(player.combatant, enemy.combatant, hit, Vector3.ZERO)
	check(enemy.is_helpless(), "staggered")
	await _fixture.pass_time(2.0)
	check(battle.compass.position.is_zero_approx(), "the interrupted rally pushed nothing")


func test_a_finished_rally_pushes_the_compass() -> void:
	var battle := _begin()
	var enemy := _fixture.add_enemy("caster", E.SWIFT, Vector3.ZERO)
	enemy.use((enemy.definition as EnemyDefinition).rally, Vector3.BACK)
	await _fixture.pass_time(2.6)
	check_equal(Emblem.nearest(battle.compass.position), E.SWIFT, "toward its emblem")


func test_the_defeated_stay_on_the_floor() -> void:
	_begin()
	var enemy := _fixture.add_enemy("grunt", E.SWIFT, Vector3.ZERO)
	await _fixture.pass_time(0.2)
	enemy.combatant.health.take(99999.0)
	await _fixture.pass_time(1.0)
	check(absf(enemy.global_position.y) < 0.2, "did not fall through the world")


## The slot for real models: a scene with an AnimationPlayer behind the same interface.
func test_a_model_scene_can_replace_the_figure() -> void:
	_begin()
	var definition: CharacterDefinition = load("res://data/characters/rusk.tres").duplicate()
	definition.visual = _model_scene(definition.combo[0].animation)
	var actor := _fixture._add(definition, Faction.Id.PLAYER, E.FANG, Vector3.ZERO)
	var visual := actor.find_children("*", "ModelVisual", true, false)[0] as ModelVisual
	actor.use(definition.combo[0], Vector3.FORWARD)
	check_equal(visual.animation_player.current_animation, "Attack_A", "mapped clip plays")
	await _fixture.pass_time(1.0)
	check_equal(visual.animation_player.current_animation, "idle", "returns to idle")


func _model_scene(attack: StringName) -> PackedScene:
	var library := AnimationLibrary.new()
	for clip: String in ["Attack_A", "idle", "run"]:
		var animation := Animation.new()
		animation.length = 1.0
		animation.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(clip, animation)
	var player := AnimationPlayer.new()
	player.add_animation_library(&"", library)
	var root := ModelVisual.new()
	root.add_child(player)
	player.owner = root
	root.animation_player = player
	root.action_clips = { attack: &"Attack_A" }
	var scene := PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


## A body catches on edges that are lower than one would think.
func test_no_kerb_is_too_low_to_step_over() -> void:
	_begin()
	for step in range(2, 26):
		var high := step * 0.02
		var kerb := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(3.0, high, 3.0)
		collider.shape = shape
		collider.position = Vector3(0, high / 2.0, -3.0)
		kerb.add_child(collider)
		_fixture.add_child(kerb)
		var actor := _fixture.add_character("verity", Vector3.ZERO)
		for frame in 60:
			actor.walk(Vector3.FORWARD)
			actor.climb(Vector3.FORWARD)
			await tree.physics_frame
		check(actor.global_position.z < -2.0, "stuck at a kerb of %.2f m" % high)
		_fixture.battle.leave(actor.combatant)
		actor.free()
		kerb.free()
