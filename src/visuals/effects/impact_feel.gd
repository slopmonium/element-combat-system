class_name ImpactFeel
extends Node
## Gives blows weight: the world freezes for a few frames and the camera takes the hit too.
## Only blows that the player deals or takes count. A staged ultimate never stops time: the owner
## wants its blow to go on longer instead.

## Real seconds the world stands still.
const FREEZE_LIGHT := 0.045
const FREEZE_HEAVY := 0.090
const FREEZE_LAST := 0.130
const FREEZE_SCHISM := 0.110
const FREEZE_PARRY := 0.120
## Light blows closer together than this freeze it only once, so that a flurry keeps its pace.
const BREATH := 0.14
## Something that goes off is felt this far away, in metres.
const FELT := 14.0
## How hard the camera shakes beside a blow that shakes the ground.
const QUAKE := 1.6

@export var battle: Battle
@export var clock: BattleClock
@export var camera: OrbitCamera

var _last_freeze := -1.0


func _ready() -> void:
	battle.dealer.dealt.connect(_on_dealt)
	battle.reactions.reacted.connect(_on_reacted)
	battle.parried.connect(_on_parried)
	battle.detonated.connect(_on_detonated)
	battle.attack_swung.connect(_on_attack_swung)
	battle.combatant_joined.connect(_on_joined)
	battle.compass.regime_changed.connect(func(_change: RegimeChange) -> void: camera.shake(1.0))


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null or combatant.faction != Faction.Id.PLAYER:
		return
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if use.ability.energy_cost > 0.0 and not BurstCatalog.of(use.ability):
			camera.punch(0.22))


func _on_dealt(report: HitReport) -> void:
	if report.kind != HitReport.Kind.HIT:
		return
	if report.victim.faction == Faction.Id.PLAYER:
		_take(report)
	elif report.attacker and report.attacker.faction == Faction.Id.PLAYER:
		_deal(report)


func _deal(report: HitReport) -> void:
	if _is_staged(report.attacker):
		_shake(report, 1.0, 1.2)
	elif report.defeated:
		_freeze(FREEZE_LAST)
		_shake(report, 0.75, 1.0)
		camera.punch(0.05)
	elif report.heavy:
		_freeze(FREEZE_HEAVY)
		_shake(report, 0.6, 0.8)
	else:
		_freeze(FREEZE_LIGHT)
		_shake(report, 0.16, 0.35)


## Whether a fighter is in the middle of an ultimate with a scene of its own.
func _is_staged(fighter: Combatant) -> bool:
	var actor := fighter.body as Actor
	return actor != null and actor.abilities.current != null and BurstCatalog.of(actor.abilities.current.ability) != null


func _take(report: HitReport) -> void:
	_freeze(FREEZE_HEAVY if report.heavy else FREEZE_LIGHT)
	_shake(report, 1.0 if report.heavy else 0.5, 1.3 if report.heavy else 0.7)


func _on_reacted(report: ReactionReport) -> void:
	if report.definition.family() == ReactionDefinition.Family.SCHISM:
		_freeze(FREEZE_SCHISM)
		camera.shake(1.2)
		camera.punch(0.08)


func _on_parried(by: Combatant, attacker: Combatant) -> void:
	_freeze(FREEZE_PARRY)
	clock.slow(0.35, 0.55)
	camera.punch(0.12)
	camera.shake(0.8)
	camera.shove(attacker.position - by.position, 1.0)


func _on_detonated(_by: Combatant, blast: BlastDefinition, at: Vector3) -> void:
	camera.shake(0.28 * blast.reach() * _nearness(at))


func _on_attack_swung(_attacker: Combatant, hit: HitDefinition, origin: Vector3, _forward: Vector3) -> void:
	if hit.shakes_ground:
		camera.shake(QUAKE * _nearness(origin))


## 1 right beside the player, and 0 where nothing is felt any more.
func _nearness(at: Vector3) -> float:
	return 1.0 - clampf(camera.target.global_position.distance_to(at) / FELT, 0.0, 1.0) if camera.target else 0.0


func _shake(report: HitReport, rumble: float, shove: float) -> void:
	camera.shake(rumble)
	if report.attacker and report.attacker != report.victim:
		camera.shove(report.victim.position - report.attacker.position, shove)


func _freeze(real_seconds: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if real_seconds <= FREEZE_LIGHT and now - _last_freeze < BREATH:
		return
	_last_freeze = now
	clock.freeze(real_seconds)
