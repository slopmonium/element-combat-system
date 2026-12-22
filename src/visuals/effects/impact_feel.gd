class_name ImpactFeel
extends Node
## Gives blows weight: brief freezes and camera shake.

@export var battle: Battle
@export var clock: BattleClock
@export var camera: OrbitCamera


func _ready() -> void:
	battle.dealer.dealt.connect(_on_dealt)
	battle.reactions.reacted.connect(_on_reacted)
	battle.parried.connect(_on_parried)
	battle.combatant_joined.connect(_on_joined)
	battle.compass.regime_changed.connect(func(_change: RegimeChange) -> void: camera.shake(1.0))


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null or combatant.faction != Faction.Id.PLAYER:
		return
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if use.ability.energy_cost > 0.0:
			camera.punch(0.22))


func _on_dealt(report: HitReport) -> void:
	if report.kind != HitReport.Kind.HIT:
		return
	if report.victim.faction == Faction.Id.PLAYER:
		camera.shake(0.9 if report.heavy else 0.45)
	elif report.heavy:
		clock.hit_stop(0.075)
		camera.shake(0.6)
	else:
		clock.hit_stop(0.022)


func _on_reacted(report: ReactionReport) -> void:
	if report.definition.family() == ReactionDefinition.Family.SCHISM:
		clock.hit_stop(0.09)
		camera.shake(1.2)
		camera.punch(0.08)


func _on_parried(_by: Combatant, _attacker: Combatant) -> void:
	clock.hit_stop(0.1)
	clock.slow(0.35, 0.55)
	camera.punch(0.12)
	camera.shake(0.8)
