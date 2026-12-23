class_name BurstDirector
extends Node3D
## Notices ultimates that are staged, puts on their shows, and lets the camera film them if the
## player wants that. It has to come after the fighters in the tree and before the camera.

@export var battle: Battle
@export var effects: EffectFactory
@export var scenes: SceneCamera
@export var settings: GraphicsSettings

var _shows: Array[BurstShow] = []
var _filmed: BurstPerformance # null when the camera is with the player


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _process(delta: float) -> void:
	for show in _shows.duplicate() as Array[BurstShow]:
		show.performance.advance(delta)
		show.advance(delta)
		if show.is_over():
			_shows.erase(show)
			show.queue_free()
	if _filmed and not _filmed.is_live():
		_filmed = null
		scenes.stop()


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null or combatant.faction != Faction.Id.PLAYER:
		return
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		var burst := BurstCatalog.of(use.ability)
		if burst:
			_stage(burst, use))


func _stage(burst: BurstDefinition, use: AbilityUse) -> void:
	var performance := BurstPerformance.new(use)
	var show := burst.show.instantiate() as BurstShow
	show.effects = effects
	add_child(show)
	show.begin(performance)
	_shows.append(show)
	if settings.display.burst_camera:
		_film(burst.camera, performance)


func _film(scene: CameraScene, performance: BurstPerformance) -> void:
	_filmed = performance
	var stage := CameraStage.new(performance.actor, -performance.ground.basis.z, func(title: StringName) -> Vector3:
		return performance.joint(title).origin)
	scenes.play(scene, stage, func() -> float: return performance.seconds)
