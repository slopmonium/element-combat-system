class_name Sandbox
extends Node3D
## A place and everyone in it: connects the battle, the team, the enemies and the interface.

const REVIVE_DELAY := 1.5

@export var battle: Battle
@export var team: Team
@export var controller: PlayerController
@export var chain_attack: ChainAttack
@export var rewards: RegimeRewards
@export var spawner: EnemySpawner
@export var succession: Succession
@export var camera: OrbitCamera
@export var hud: Hud
@export var sound: SoundStage
@export var sparks: SparkVfx
@export var graphics: GraphicsDirector
@export var footing: SafeFooting
@export var lineup: Lineup

var place: Place

## Whoever is on the way to another place, for which a new sandbox opens.
static var _travellers: Array[CharacterDefinition] = []


## Entering the tree comes before the parts' own _ready, some of which need the place.
func _enter_tree() -> void:
	place = (load(Journey.destination().scene) as PackedScene).instantiate()
	place.welcome_from(Visit.came_from)
	add_child(place)
	move_child(place, 0)
	graphics.place = place
	footing.lowest = place.lowest
	place.left.connect(_leave)
	place.bound_for.connect(_walk)
	place.called_up.connect(func(inhabitant: Inhabitant) -> void: spawner.settle([inhabitant]))
	place.sent_home.connect(spawner.dismiss)
	hud.set_political(Journey.destination().political)
	hud.set_training(Journey.destination().training)
	lineup.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(place.gathering_yaw)), place.gathering)
	lineup.understudies = Roster.all()
	sound.voice = PlaceVoice.of(Journey.destination().id)
	place.hushed.connect(sound.hush)


func _ready() -> void:
	place.host(battle)
	place.watch(battle.compass)
	place.welcome(team)
	if not Journey.destination().political:
		hud.quiet.watch.ended.connect(battle.compass.clear) # every fight starts from the centre
	Cast.prepare() # while loading, so that nobody's arrival costs a frame
	team.setup(battle)
	controller.setup(battle)
	chain_attack.setup(battle)
	rewards.setup(battle)
	succession.setup(battle)
	spawner.setup(battle, place)
	spawner.arrived.connect(succession.welcome)
	team.assembled.connect(_follow_active)
	team.swapped.connect(func(_from: Actor, _to: Actor) -> void: _follow_active())
	team.wiped.connect(_on_team_wiped)
	hud.menu.team_chosen.connect(_exchange_team)
	hud.menu.travel_requested.connect(_travel)
	hud.menu.team_page.presented.connect(lineup.present)
	hud.menu.team_page.withdrawn.connect(lineup.dismiss)
	hud.training.spawn_requested.connect(_spawn)
	hud.training.clear_requested.connect(spawner.clear)
	hud.training.restore_requested.connect(team.restore)
	hud.training.charge_requested.connect(team.charge)
	spawner.count_changed.connect(hud.training.show_count)
	_field_team(_travellers if _travellers else Roster.starting_team(), place.arrival)
	_travellers = []
	camera.snap_to(team.active.global_position, deg_to_rad(place.arrival_yaw))
	spawner.settle(place.inhabitants())
	place.settled()


## What is worth doing behind a loading screen. Call it before the scene is first drawn, which
## would otherwise prepare every shader at once.
func preparations() -> Array[LoadingStep]:
	return Unveiling.steps(self, Journey.destination().caption) + Rehearsal.steps(camera, EffectSamples.all(sparks.detail)) + Rehearsal.overlay_steps(self, EffectSamples.overlays()) + Rehearsal.mask_steps(self, func() -> Node: return ActorVisual.of(team.active)) + SamplePreparer.steps(sound.all_streams() + place.streams()) + graphics.rehearsal()


func _exchange_team(definitions: Array[CharacterDefinition]) -> void:
	_field_team(definitions, team.active.global_position)


func _field_team(definitions: Array[CharacterDefinition], at: Vector3) -> void:
	battle.clear_leftovers()
	team.assemble(definitions, at)


func _spawn(definition: EnemyDefinition, emblem: Emblem.Id) -> void:
	spawner.spawn_pack(definition, emblem, team.active.global_position)


func _travel(to: PlaceDefinition) -> void:
	_travellers = team.definitions()
	Journey.travel(get_tree(), to)


func _walk(to: StringName) -> void:
	_travellers = team.definitions()
	Journey.walk(get_tree(), Journey.find(to))


## Whoever walks out of a place comes to the first one.
func _leave() -> void:
	_travel(Journey.all()[0])


func _follow_active() -> void:
	camera.target = team.active


## Nobody loses in the sandbox. The team simply gets back up, where the place wants it to.
func _on_team_wiped() -> void:
	await get_tree().create_timer(REVIVE_DELAY, false).timeout
	var fallen_at := team.active.global_position
	var spot := place.fall_back()
	_field_team(team.definitions(), spot if spot != Vector3.INF else fallen_at)
