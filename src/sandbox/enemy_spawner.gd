class_name EnemySpawner
extends Node3D
## Puts enemies into the world and clears them away.

signal count_changed(count: int)
## Somebody has come who is not a false copy of anybody.
signal arrived(enemy: Actor)

const FOLDER := "res://data/enemies"
const LIMIT := 8
## With those who only look like enemies.
const MOST_BODIES := 12
const CORPSE_TIME := 3.0
const SPAWN_DISTANCE := 8.0
## How far those of a pack stand from the first of them.
const PACK_DISTANCE := 2.6
## Nobody appears closer to anyone than this.
const ELBOW_ROOM := 2.0

@export var enemy_scene: PackedScene

var _battle: Battle
var _place: Place
var _tokens := AttackTokens.new()


static func archetypes() -> Array[EnemyDefinition]:
	var result: Array[EnemyDefinition] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	return result


## Those who only come along with others, too.
static func everyone() -> Array[EnemyDefinition]:
	var result := archetypes()
	for kind in archetypes():
		result.append_array(kind.companions)
	return result


func setup(battle: Battle, place: Place) -> void:
	_battle = battle
	_place = place


func living_count() -> int:
	return _battle.registry.all().filter(func(combatant: Combatant) -> bool:
		return combatant.faction == Faction.Id.ENEMY and combatant.is_alive() and not combatant.hollow).size()


## Puts one a few steps away from [param near]. Returns null when there are enough already. The
## [param emblem] only counts for those who can wear any.
func spawn(definition: EnemyDefinition, emblem: Emblem.Id, near: Vector3) -> Actor:
	if living_count() >= LIMIT:
		return null
	return _face(_place_at(_free_spot(near, SPAWN_DISTANCE), definition, emblem), near)


## Puts as many as come at once side by side, or as many of them as there is room for.
func spawn_pack(definition: EnemyDefinition, emblem: Emblem.Id, near: Vector3) -> void:
	var first := spawn(definition, emblem, near)
	var others: Array[EnemyDefinition] = []
	others.resize(definition.pack - 1)
	others.fill(definition)
	for other in others + definition.companions:
		if first == null or living_count() >= LIMIT:
			return
		_face(_place_at(_free_spot(first.global_position, PACK_DISTANCE), other, emblem), near)


## Puts everyone where they live.
func settle(inhabitants: Array[Inhabitant]) -> void:
	for inhabitant in inhabitants:
		var enemy := _place_at(inhabitant.at, inhabitant.definition, inhabitant.emblem)
		enemy.combatant.feuding = inhabitant.feuds
		inhabitant.brain = EnemyBrain.of(enemy)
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
		if inhabitant.definition.habit:
			inhabitant.brain.habit = inhabitant.definition.habit.duty_from(inhabitant.middle)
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
	enemy.position = to_local(at) # before it is there, or it bumps into whoever stands in the middle
	add_child(enemy)
	enemy.setup(_battle, definition, Faction.Id.ENEMY, definition.emblem_for(emblem))
	enemy.reset_physics_interpolation()
	EnemyBrain.of(enemy).setup(definition, _battle, _tokens)
	(enemy.get_node(^"Keg") as PowderKeg).setup(_battle, definition.keg)
	(enemy.get_node(^"Shelter") as Shelter).setup(_battle, definition.shelter)
	(enemy.get_node(^"Moult") as Moult).setup(_battle, definition.shell)
	(enemy.get_node(^"FrontGuard") as FrontGuard).setup(definition.shell)
	(enemy.get_node(^"Doubles") as Doubles).setup(_battle, definition.doubles, _add_double)
	enemy.fell.connect(_on_enemy_fell.bind(enemy))
	count_changed.emit(living_count())
	if not definition.hollow:
		arrived.emit(enemy)
	return enemy


## Gives null when there are too many bodies already.
func _add_double(at: Vector3, definition: EnemyDefinition, emblem: Emblem.Id) -> Actor:
	var bodies := _battle.registry.all().filter(func(combatant: Combatant) -> bool: return combatant.faction == Faction.Id.ENEMY).size()
	return _place_at(at, definition, emblem) if bodies < MOST_BODIES else null


static func _face(enemy: Actor, toward: Vector3) -> Actor:
	enemy.motor.face_now(toward - enemy.global_position)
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


func _free_spot(near: Vector3, distance: float) -> Vector3:
	for attempt in 12:
		var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(0.75, 1.15) * distance
		if not Ground.is_under(_place, near + offset, 2.0, 4.0):
			continue
		var spot := Ground.under(_place, near + offset, 2.0, 4.0)
		if _place.has_room_at(spot) and _battle.registry.all().all(func(other: Combatant) -> bool:
				return CombatantRegistry.flat_distance(other.position, spot) > minf(ELBOW_ROOM, distance * 0.5)):
			return spot
	return near
