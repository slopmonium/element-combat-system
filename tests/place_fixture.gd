class_name PlaceFixture
extends RefCounted
## The game, opened in one of its places, for tests that go there.

var game: Sandbox
var walker: Actor

var _tree: SceneTree


## Awaitable.
static func open(tree: SceneTree, place: String) -> PlaceFixture:
	var fixture := PlaceFixture.new()
	fixture._tree = tree
	Visit.begin()
	Journey.head_for(load("res://data/places/%s.tres" % place))
	fixture.game = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	tree.root.add_child(fixture.game)
	fixture.game.controller.set_physics_process(false)
	fixture.walker = fixture.game.team.active
	fixture.walker.protected = true
	await fixture.pass_time(0.3)
	return fixture


func close() -> void:
	game.free()
	Journey.head_for(Journey.all()[0])


func part(path: NodePath) -> Node:
	return game.place.get_node(path)


func put(at: Vector3) -> void:
	walker.motor.stop()
	walker.global_position = at
	await pass_time(0.1)


func pass_time(seconds: float) -> void:
	for frame in ceili(seconds * Engine.physics_ticks_per_second):
		await _tree.physics_frame


## Looks from one point to another, instead of following the walker.
func look(from: Vector3, to: Vector3) -> void:
	game.camera.set_process(false)
	game.camera.set_physics_process(false)
	(game.camera.get_node(^"Lens") as Camera3D).look_at_from_position(from, to)


## Where the walker got stuck, or empty if it reached the last of [param ways].
func walk(ways: Array[Vector3]) -> String:
	await put(ways[0] + Vector3.UP * 0.3)
	var wayfarer := Wayfarer.new(walker)
	for way in ways:
		if not await wayfarer.reach(way):
			return "stuck at %s on the way to %s" % [walker.global_position.snappedf(0.1), way]
	return ""
