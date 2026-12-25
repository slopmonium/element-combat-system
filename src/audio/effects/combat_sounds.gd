class_name CombatSounds
extends Node
## Lets the fight be heard: weapons, blows, warnings, reactions.

const CHEST := Vector3.UP

@export var battle: Battle
@export var world: WorldSounds
@export var sounds: CombatSoundSet


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)
	battle.attack_swung.connect(_on_attack_swung)
	battle.dealer.dealt.connect(_on_dealt)
	battle.projectile_launched.connect(_on_projectile_launched)
	battle.field_placed.connect(func(field: LingeringField) -> void:
		world.play(sounds.emblems.get(field.owner_combatant.emblem), field.global_position))
	battle.onslaught_begun.connect(func(onslaught: Onslaught) -> void:
		if onslaught.definition.hit.marks:
			world.play(sounds.emblems.get(onslaught.attacker.emblem), onslaught.attacker.heart))
	battle.parried.connect(func(by: Combatant, attacker: Combatant) -> void:
		world.play(sounds.parry, (by.position + attacker.position) / 2.0 + CHEST))
	battle.rallied.connect(func(combatant: Combatant) -> void: world.play(sounds.rally, combatant.position + CHEST))
	battle.reactions.reacted.connect(func(report: ReactionReport) -> void:
		world.play(sounds.reactions.get(report.definition.family()), report.position + CHEST))


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null:
		return
	combatant.shelter.changed.connect(func(is_up: bool) -> void:
		if combatant.shelter.holder:
			world.play(sounds.tied if is_up else sounds.torn, actor.global_position + CHEST))
	actor.staggered.connect(func() -> void: world.play(sounds.stagger, actor.global_position + CHEST))
	actor.scattered.connect(func() -> void: world.play(sounds.pages, actor.global_position + CHEST))
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if use.ability.energy_cost > 0.0:
			world.play(sounds.ultimate, actor.global_position + CHEST))
	if combatant.faction == Faction.Id.ENEMY:
		_warn_of(actor)


## As the gold and red glints do.
func _warn_of(actor: Actor) -> void:
	actor.abilities.parry_window_opened.connect(func() -> void: world.play(sounds.glint, actor.global_position + CHEST))
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if not use.ability.can_be_parried() and use.has_target():
			world.play(sounds.danger, actor.global_position + CHEST))


func _on_attack_swung(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> void:
	var place := origin + forward * hit.forward_offset + CHEST
	world.play(sounds.swing_of(_weapon_of(attacker), hit.heavy), place)
	if hit.marks:
		world.play(sounds.emblems.get(attacker.emblem), place)


func _on_projectile_launched(projectile: Projectile) -> void:
	world.play(sounds.shot, projectile.global_position)


## Reactions have a sound of their own, and burning or shared pain would only be noise.
func _on_dealt(report: HitReport) -> void:
	if report.sheltered:
		world.play(sounds.held, report.position + CHEST)
	elif report.kind == HitReport.Kind.HIT or report.kind == HitReport.Kind.ECHO:
		world.play(sounds.blow_of(_weapon_of(report.attacker), report.heavy), report.position + CHEST)
	if report.defeated:
		world.play(sounds.defeat, report.position + CHEST)


static func _weapon_of(combatant: Combatant) -> FigureDefinition.Weapon:
	var actor := combatant.body as Actor if combatant else null
	return actor.definition.figure.weapon if actor and actor.definition.figure else FigureDefinition.Weapon.CLUB
