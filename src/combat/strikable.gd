class_name Strikable
extends Node3D
## Something in the world that is no fighter, but notices the blows and shots of the team, and what
## goes off beside it, whoever's it is.

signal struck(hit: HitDefinition)

const GROUP := &"strikable"

## What it is made of, for whoever lets it be heard.
enum Stuff { WOOD, DRUM }

@export var stuff := Stuff.WOOD
## How close to its middle a blow has to reach.
@export var radius := 1.0
@export var available := true

var _shots: Array[Projectile] = []


func _init(made_of := Stuff.WOOD, wide := 1.0) -> void:
	stuff = made_of
	radius = wide


func _enter_tree() -> void:
	add_to_group(GROUP)
	set_physics_process(false)


func watch(battle: Battle) -> void:
	battle.attack_swung.connect(_on_attack_swung)
	battle.projectile_launched.connect(_on_projectile_launched)
	battle.detonated.connect(_on_detonated)


func take(hit: HitDefinition) -> void:
	struck.emit(hit)


## Only runs while something is in the air.
func _physics_process(_delta: float) -> void:
	for index in range(_shots.size() - 1, -1, -1):
		var shot := _shots[index] if is_instance_valid(_shots[index]) else null
		if shot == null or shot.is_queued_for_deletion():
			_shots.remove_at(index)
		elif available and shot.global_position.distance_to(global_position) <= radius + shot.definition.size:
			_shots.remove_at(index)
			shot.stop()
			take(shot.definition.hit)
	set_physics_process(not _shots.is_empty())


func _on_projectile_launched(shot: Projectile) -> void:
	if available and shot.owner_combatant.allegiance() == Faction.Id.PLAYER:
		_shots.append(shot)
		set_physics_process(true)


func _on_attack_swung(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> void:
	if available and attacker.allegiance() == Faction.Id.PLAYER and hit.contains(origin, forward, global_position, radius):
		take(hit)


func _on_detonated(_by: Combatant, blast: BlastDefinition, at: Vector3) -> void:
	var hit := blast.own_hit if blast.own_hit else blast.hit
	if available and hit.contains(at, Vector3.FORWARD, global_position, radius):
		take(hit)
