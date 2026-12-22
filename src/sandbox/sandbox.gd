class_name Sandbox
extends Node3D
## The training ground: connects the battle, the team, the enemies and the interface.

const REVIVE_DELAY := 1.5

@export var battle: Battle
@export var arena: Arena
@export var team: Team
@export var controller: PlayerController
@export var chain_attack: ChainAttack
@export var rewards: RegimeRewards
@export var spawner: EnemySpawner
@export var camera: OrbitCamera
@export var hud: Hud
@export var sound: SoundStage
@export var sparks: SparkVfx


func _ready() -> void:
	arena.watch(battle.compass)
	_prepare_figures()
	team.setup(battle)
	controller.setup(battle)
	chain_attack.setup(battle)
	rewards.setup(battle)
	spawner.setup(battle)
	team.assembled.connect(_follow_active)
	team.swapped.connect(func(_from: Actor, _to: Actor) -> void: _follow_active())
	team.wiped.connect(_on_team_wiped)
	hud.menu.team_chosen.connect(_field_team)
	hud.menu.spawn_requested.connect(_spawn)
	hud.menu.clear_requested.connect(spawner.clear)
	hud.menu.restore_requested.connect(team.restore)
	spawner.count_changed.connect(hud.menu.show_enemy_count)
	_field_team(Roster.starting_team())
	camera.snap_to(team.active.global_position, 0.0)
	_spawn_opening_group()


## What is worth doing behind a loading screen. Call it before the scene is first drawn, which
## would otherwise prepare every shader at once.
func preparations() -> Array[LoadingStep]:
	return Unveiling.steps(self) + Rehearsal.steps(camera, EffectSamples.all(sparks.detail)) + SamplePreparer.steps(sound.all_streams())


## Builds every figure while loading, so that nobody's arrival costs a frame.
func _prepare_figures() -> void:
	for look in Cast.figures():
		FigureBuilder.prepare(look)


func _field_team(definitions: Array[CharacterDefinition]) -> void:
	var at := team.active.global_position if team.active else Vector3(0, 0, 6)
	battle.clear_leftovers()
	team.assemble(definitions, at)


func _spawn(definition: EnemyDefinition, emblem: Emblem.Id, count: int) -> void:
	for index in count:
		spawner.spawn(definition, emblem, team.active.global_position)


## Two emblems from the start, so enemies can react on the player as well.
func _spawn_opening_group() -> void:
	var by_id := {}
	for definition in EnemySpawner.archetypes():
		by_id[definition.id] = definition
	_spawn(by_id[&"grunt"], Emblem.Id.TORCH, 1)
	_spawn(by_id[&"grunt"], Emblem.Id.ROAD, 1)
	_spawn(by_id[&"caster"], Emblem.Id.CRADLE, 1)


func _follow_active() -> void:
	camera.target = team.active


## Nobody loses in the sandbox. The team simply gets back up.
func _on_team_wiped() -> void:
	await get_tree().create_timer(REVIVE_DELAY, false).timeout
	var definitions: Array[CharacterDefinition] = []
	for member in team.members:
		definitions.append(member.definition as CharacterDefinition)
	_field_team(definitions)
