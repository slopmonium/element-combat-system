class_name FightWatch
extends Node
## Tells when a fight begins and when it is over.

signal began
signal ended

## A fight begins when an enemy is this close, and goes on until none is within the second
## distance for some seconds.
const NEAR := 5.5
const FAR := 26.0
const LULL := 3.5

@export var battle: Battle
## Whether foes without any ideology count, such as wild creatures.
@export var minds_creatures := true

var is_fighting := false

var _lull := 0.0


func _ready() -> void:
	battle.dealer.dealt.connect(func(report: HitReport) -> void:
		if _matters(report.victim) and (report.attacker == null or _matters(report.attacker)):
			_begin())


func _physics_process(delta: float) -> void:
	if _has_enemy_within(FAR if is_fighting else NEAR):
		_begin()
		return
	_lull += delta
	if is_fighting and _lull >= LULL:
		is_fighting = false
		ended.emit()


func _begin() -> void:
	_lull = 0.0
	if not is_fighting:
		is_fighting = true
		began.emit()


func _has_enemy_within(reach: float) -> bool:
	for fighter in battle.registry.all():
		if fighter.faction == Faction.Id.PLAYER and fighter.on_field and fighter.is_alive():
			return battle.registry.hostile_to(fighter, fighter.position, reach).any(func(foe: Combatant) -> bool: return not foe.calm and _matters(foe))
	return false


func _matters(fighter: Combatant) -> bool:
	return minds_creatures or fighter.emblem != Emblem.Id.NONE
