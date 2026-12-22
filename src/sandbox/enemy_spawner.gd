class_name EnemySpawner
extends Node3D
## Puts enemies into the arena and clears them away.

signal count_changed(count: int)

const FOLDER := "res://data/enemies"
const LIMIT := 8
const CORPSE_TIME := 3.0
const SPAWN_DISTANCE := 8.0

@export var enemy_scene: PackedScene

var _battle: Battle
var _tokens := AttackTokens.new()


static func archetypes() -> Array[EnemyDefinition]:
	var result: Array[EnemyDefinition] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	return result


func setup(battle: Battle) -> void:
	_battle = battle


func living_count() -> int:
	return _battle.registry.all().filter(func(combatant: Combatant) -> bool:
		return combatant.faction == Faction.Id.ENEMY and combatant.is_alive()).size()


## Returns null when the arena is full.
func spawn(definition: EnemyDefinition, emblem: Emblem.Id, near: Vector3) -> Actor:
	if living_count() >= LIMIT:
		return null
	var enemy: Actor = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = _free_spot(near)
	enemy.setup(_battle, definition, Faction.Id.ENEMY, emblem)
	enemy.motor.face_now(near - enemy.global_position)
	enemy.reset_physics_interpolation()
	var brain: EnemyBrain = enemy.get_node(^"Brain")
	brain.setup(definition, _battle, _tokens)
	enemy.fell.connect(_on_enemy_fell.bind(enemy))
	count_changed.emit(living_count())
	return enemy


func clear() -> void:
	for enemy: Actor in get_children():
		_battle.leave(enemy.combatant)
		enemy.queue_free()
	count_changed.emit(0)


## Bodies outlast any delayed reaction that still refers to them.
func _on_enemy_fell(enemy: Actor) -> void:
	count_changed.emit(living_count())
	await get_tree().create_timer(CORPSE_TIME, false).timeout
	if is_instance_valid(enemy) and not enemy.is_queued_for_deletion():
		_battle.leave(enemy.combatant)
		enemy.queue_free()


func _free_spot(near: Vector3) -> Vector3:
	var limit := Arena.APOTHEM - 2.5
	for attempt in 12:
		var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(0.75, 1.15) * SPAWN_DISTANCE
		var spot := (near + offset) * Vector3(1, 0, 1)
		if spot.length() < limit and _battle.registry.all().all(func(other: Combatant) -> bool:
				return CombatantRegistry.flat_distance(other.position, spot) > 2.0):
			return spot
	return Vector3.ZERO
