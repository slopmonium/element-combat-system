class_name BattleFixture
extends Node3D
## A bare battle with a floor, for tests that need living actors.

const ACTOR: PackedScene = preload("res://scenes/actor.tscn")
const ENEMY: PackedScene = preload("res://scenes/enemy.tscn")

var battle := Battle.new()


static func create(tree: SceneTree) -> BattleFixture:
	var fixture := BattleFixture.new()
	tree.root.add_child(fixture)
	return fixture


func _ready() -> void:
	add_child(battle)
	var shape := BoxShape3D.new()
	shape.size = Vector3(80, 1, 80)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = -0.5
	var ground := StaticBody3D.new()
	ground.add_child(collider)
	add_child(ground)


func add_character(id: String, at: Vector3) -> Actor:
	var definition: CharacterDefinition = load("res://data/characters/%s.tres" % id)
	return _add(definition, Faction.Id.PLAYER, definition.emblem, at)


func add_enemy(id: String, emblem: Emblem.Id, at: Vector3, scene := ACTOR) -> Actor:
	return _add(load("res://data/enemies/%s.tres" % id), Faction.Id.ENEMY, emblem, at, scene)


## A creature with a mind of its own.
func add_creature(id: String, at: Vector3) -> Actor:
	var creature := _add(load("res://data/creatures/%s.tres" % id), Faction.Id.ENEMY, Emblem.Id.NONE, at, ENEMY)
	return _wake(creature)


## An enemy with a mind of its own.
func add_minded(id: String, emblem: Emblem.Id, at: Vector3) -> Actor:
	return _wake(_add(load("res://data/enemies/%s.tres" % id), Faction.Id.ENEMY, emblem, at, ENEMY))


func _wake(enemy: Actor) -> Actor:
	(enemy.get_node(^"Brain") as EnemyBrain).setup(enemy.definition as EnemyDefinition, battle, AttackTokens.new())
	(enemy.get_node(^"Shelter") as Shelter).setup(battle, (enemy.definition as EnemyDefinition).shelter)
	(enemy.get_node(^"Moult") as Moult).setup(battle, (enemy.definition as EnemyDefinition).shell)
	(enemy.get_node(^"FrontGuard") as FrontGuard).setup((enemy.definition as EnemyDefinition).shell)
	(enemy.get_node(^"Doubles") as Doubles).setup(battle, (enemy.definition as EnemyDefinition).doubles, _make_double)
	return enemy


func _make_double(at: Vector3, definition: EnemyDefinition, emblem: Emblem.Id) -> Actor:
	return _wake(_add(definition, Faction.Id.ENEMY, emblem, at, ENEMY))


func pass_time(seconds: float) -> void:
	for frame in ceili(seconds * Engine.physics_ticks_per_second):
		await get_tree().physics_frame


## A hit that only leaves a mark.
static func touch() -> HitDefinition:
	var hit := HitDefinition.new()
	hit.damage = 0.01
	hit.marks = true
	hit.poise_damage = 0.0
	hit.knockback = 0.0
	return hit


func _add(definition: ActorDefinition, faction: Faction.Id, emblem: Emblem.Id, at: Vector3, scene := ACTOR) -> Actor:
	var actor: Actor = scene.instantiate()
	actor.position = at # before it is there, or it bumps into whoever stands in the middle
	add_child(actor)
	actor.setup(battle, definition, faction, emblem)
	return actor
