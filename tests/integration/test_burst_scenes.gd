extends TestCase
## Ultimates on stage: the camera films them and comes back, and nothing is left over.

const BURSTS: PackedStringArray = ["verity", "isolde", "ember", "oma", "rusk", "wren"]

var _sandbox: Sandbox
var _fixture: BattleFixture


func after_each() -> void:
	if _sandbox:
		_sandbox.free()
	if _fixture:
		_fixture.free()


func _begin(leader: String, filmed := true) -> Actor:
	_sandbox = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	tree.root.add_child(_sandbox)
	_settings().display.burst_camera = filmed
	_sandbox.spawner.clear()
	_sandbox.controller.enabled = false
	var team: Array[CharacterDefinition] = [load("res://data/characters/%s.tres" % leader), load("res://data/characters/ember.tres"), load("res://data/characters/wren.tres")]
	_sandbox.team.assemble(team, Vector3(0, 0.1, 4))
	await _pass_time(0.3)
	return _sandbox.team.active


func _settings() -> GraphicsSettings:
	return _sandbox.get_node(^"Graphics")


func _scenes() -> SceneCamera:
	return _sandbox.hud.scenes


func _shows() -> int:
	return _sandbox.get_node(^"Bursts").get_child_count()


func _lens() -> Camera3D:
	return _sandbox.camera.get_node(^"Lens")


func _pass_time(seconds: float) -> void:
	for frame in ceili(seconds * Engine.physics_ticks_per_second):
		await tree.physics_frame
	await tree.process_frame


func _burst(actor: Actor, target: Combatant = null) -> AbilityDefinition:
	var ability := (actor.definition as CharacterDefinition).ultimate
	actor.combatant.energy.gain(1000.0)
	actor.use(ability, Vector3.FORWARD, target)
	return ability


## Where the player's own view would have the lens: behind the camera's pivot.
func _is_behind_shoulder() -> bool:
	var arm := _lens().global_position - _sandbox.camera.global_position
	return arm.normalized().dot(_sandbox.camera.global_basis.z) > 0.98


func test_the_view_leaves_for_a_burst_and_comes_back() -> void:
	for leader in BURSTS:
		var actor := await _begin(leader)
		check(_is_behind_shoulder(), "%s: the player's own view" % leader)
		var ability := _burst(actor)
		await _pass_time(0.4)
		check(_scenes().is_playing(), "%s: a scene plays" % leader)
		check(not _is_behind_shoulder(), "%s: seen from elsewhere" % leader)
		check(not _sandbox.camera.turnable, "%s: nobody turns blindly" % leader)
		check(actor.combatant.invulnerable, "%s: cannot be hurt" % leader)
		check_equal(Engine.time_scale, 1.0, "%s: the fight goes on" % leader)
		await _pass_time(ability.duration)
		check(not _scenes().is_playing(), "%s: the scene is over" % leader)
		check(_is_behind_shoulder() and _sandbox.camera.turnable, "%s: the view is back" % leader)
		check_near(_sandbox.hud.party.get_parent_control().modulate.a, 1.0, "%s: so is the interface" % leader)
		await _pass_time(1.0)
		check_equal(_shows(), 0, "%s: nothing is left" % leader)
		_sandbox.free()


func test_a_broken_burst_clears_the_stage() -> void:
	for leader in BURSTS:
		var actor := await _begin(leader)
		_burst(actor)
		await _pass_time(1.0)
		check_equal(_shows(), 1, "%s: on stage" % leader)
		actor.abilities.interrupt()
		await _pass_time(0.6)
		check(not _scenes().is_playing() and _is_behind_shoulder(), "%s: the view is back" % leader)
		check_equal(_shows(), 0, "%s: the stage is empty" % leader)
		_sandbox.free()


func test_a_new_team_in_the_middle_of_a_burst() -> void:
	for leader in BURSTS:
		var actor := await _begin(leader)
		_burst(actor)
		await _pass_time(0.8)
		_sandbox.team.assemble(Roster.starting_team(), Vector3.ZERO)
		await _pass_time(1.2)
		check(not _scenes().is_playing() and _is_behind_shoulder(), "%s: the view is back" % leader)
		check_equal(_shows(), 0, "%s: the stage is empty" % leader)
		_sandbox.free()


func test_foes_who_vanish_do_not_stop_the_show() -> void:
	for leader in BURSTS:
		var actor := await _begin(leader)
		for spot: Vector3 in [Vector3(-1, 0, -3), Vector3(1, 0, -4)]:
			var foe := _sandbox.spawner.spawn(load("res://data/enemies/grunt.tres"), Emblem.Id.SWIFT, Vector3.ZERO)
			foe.get_node(^"Brain").set_physics_process(false)
			foe.global_position = actor.global_position + spot
		var ability := _burst(actor)
		await _pass_time(1.6)
		_sandbox.spawner.clear()
		await _pass_time(ability.duration)
		check_equal(_shows(), 0, "%s: played to its end" % leader)
		_sandbox.free()


func test_the_view_stays_for_those_who_want_that() -> void:
	var actor := await _begin("verity", false)
	_burst(actor)
	await _pass_time(0.8)
	check(not _scenes().is_playing() and _is_behind_shoulder(), "the player's own view")
	check_equal(_shows(), 1, "but the show goes on")


func test_the_interface_makes_room_without_letting_go_of_fingers() -> void:
	var actor := await _begin("isolde")
	_burst(actor)
	await _pass_time(0.5)
	var frame := _sandbox.hud.party.get_parent_control()
	check_near(frame.modulate.a, 0.0, "out of sight")
	check(frame.visible, "but still there for whoever holds the stick")


## A small room, a corner and a low ceiling, with the performer facing every way.
func test_the_lens_stays_out_of_walls() -> void:
	_fixture = BattleFixture.create(tree)
	for wall: Array in [[Vector3(12, 1, 12), Vector3(0, -0.5, 0)], [Vector3(1, 8, 12), Vector3(3.5, 4, 0)], [Vector3(12, 8, 1), Vector3(0, 4, 4)], [Vector3(12, 1, 12), Vector3(0, 6.5, 0)]]:
		_add_wall(wall[0], wall[1])
	var actor := _fixture.add_character("verity", Vector3(0.5, 0, 0.5))
	await _fixture.pass_time(0.2)
	var shown := 0
	for burst in BurstCatalog.all():
		for turn in 8:
			var stage := CameraStage.new(actor, Vector3.FORWARD.rotated(Vector3.UP, turn * TAU / 8.0), func(_joint: StringName) -> Vector3: return actor.global_position + Vector3.UP * 1.5)
			var framer := ShotFramer.new(stage)
			for shot in burst.camera.shots:
				for step in 5:
					var view := framer.view(shot, lerpf(shot.from, shot.until, step / 4.0))
					if view == null:
						continue
					shown += 1
					check(not _is_inside_something(view.place.origin), "%s, turned %d: %s at %s" % [burst.ability, turn, shot.resource_name, view.place.origin])
	check(shown > 100, "most shots still find a place")


func _add_wall(size: Vector3, at: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	var wall := StaticBody3D.new()
	wall.collision_layer = Ground.SOLID | Ground.OPAQUE
	wall.position = at
	wall.add_child(collider)
	_fixture.add_child(wall)


func _is_inside_something(at: Vector3) -> bool:
	var ball := SphereShape3D.new()
	ball.radius = 0.1
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.transform.origin = at
	query.collision_mask = Ground.OPAQUE
	return not _fixture.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()
