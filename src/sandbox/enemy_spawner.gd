class_name EnemySpawner
extends Node3D
## Puts enemies into the world and clears them away.

signal count_changed(count: int)

const FOLDER := "res://data/enemies"
const LIMIT := 8
const CORPSE_TIME := 3.0
const SPAWN_DISTANCE := 8.0

@export var enemy_scene: PackedScene

var _battle: Battle
var _place: Place
var _tokens := AttackTokens.new()


static func archetypes() -> Array[EnemyDefinition]:
	var result: Array[EnemyDefinition] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	return result


func setup(battle: Battle, place: Place) -> void:
	_battle = battle
	_place = place


func living_count() -> int:
	return _battle.registry.all().filter(func(combatant: Combatant) -> bool:
		return combatant.faction == Faction.Id.ENEMY and combatant.is_alive()).size()


## Puts one a few steps away from [param near]. Returns null when there are enough already.
func spawn(definition: EnemyDefinition, emblem: Emblem.Id, near: Vector3) -> Actor:
	if living_count() >= LIMIT:
		return null
	var enemy := _place_at(_free_spot(near), definition, emblem)
	enemy.motor.face_now(near - enemy.global_position)
	return enemy


## Puts everyone where they live.
func settle(inhabitants: Array[Inhabitant]) -> void:
	for inhabitant in inhabitants:
		var enemy := _place_at(inhabitant.at, inhabitant.definition, inhabitant.emblem)
		inhabitant.brain = _brain_of(enemy)
		inhabitant.brain.territory.berth = inhabitant.berth
		inhabitant.brain.territory.outlook = inhabitant.toward
		inhabitant.brain.territory.watch = inhabitant.watch
		if inhabitant.line:
			inhabitant.line.enlist(enemy, inhabitant.leads)
			inhabitant.brain.line = inhabitant.line
		if inhabitant.masquerade:
			inhabitant.masquerade.enlist(enemy, _battle)
		if inhabitant.kin:
			inhabitant.kin.enlist(enemy, inhabitant.keeps_kin, _battle)
		if inhabitant.definition.duck:
			inhabitant.brain.cover = Cover.new(enemy, inhabitant.watch)
		if inhabitant.definition.sleep:
			inhabitant.brain.sleep = LightSleep.new(enemy, inhabitant.definition.sleep)
		if inhabitant.toward != Vector3.INF:
			enemy.motor.face_now(inhabitant.toward - inhabitant.at)
		enemy.fell.connect(inhabitant.fell.emit)


## Takes someone away who settled earlier, without a fight.
func dismiss(inhabitant: Inhabitant) -> void:
	if not is_instance_valid(inhabitant.brain):
		return
	var enemy := inhabitant.brain.actor
	inhabitant.brain = null
	_battle.leave(enemy.combatant)
	enemy.queue_free()
	count_changed.emit(living_count())


func _place_at(at: Vector3, definition: EnemyDefinition, emblem: Emblem.Id) -> Actor:
	var enemy: Actor = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = at
	enemy.setup(_battle, definition, Faction.Id.ENEMY, emblem)
	enemy.reset_physics_interpolation()
	_brain_of(enemy).setup(definition, _battle, _tokens)
	enemy.fell.connect(_on_enemy_fell.bind(enemy))
	count_changed.emit(living_count())
	return enemy


static func _brain_of(enemy: Actor) -> EnemyBrain:
	return enemy.get_node(^"Brain")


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
	for attempt in 12:
		var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(0.75, 1.15) * SPAWN_DISTANCE
		if not Ground.is_under(_place, near + offset, 2.0, 4.0):
			continue
		var spot := Ground.under(_place, near + offset, 2.0, 4.0)
		if _place.has_room_at(spot) and _battle.registry.all().all(func(other: Combatant) -> bool:
				return CombatantRegistry.flat_distance(other.position, spot) > 2.0):
			return spot
	return near
