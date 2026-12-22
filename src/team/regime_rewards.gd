class_name RegimeRewards
extends Node
## Pays the player's team for a regime change it caused, by distance from the old ruler.

signal rewarded(change: RegimeChange)

@export var team: Team
@export var chain_attack: ChainAttack
@export var overthrown: StatusDefinition
@export_group("Founding")
@export var shockwave_damage := 0.8
@export var shockwave_reach := 7.0
@export var shockwave_push := 7.0
@export_group("Succession")
@export var succession_heal := 0.18
@export var succession_energy := 20.0

var _battle: Battle


func setup(battle: Battle) -> void:
	_battle = battle
	_battle.compass.regime_changed.connect(_on_regime_changed)


func _on_regime_changed(change: RegimeChange) -> void:
	if change.credited != Faction.Id.PLAYER or team.active == null:
		return
	rewarded.emit(change)
	match change.kind():
		RegimeChange.Kind.FOUNDING:
			_shockwave()
		RegimeChange.Kind.SUCCESSION:
			_replenish()
		RegimeChange.Kind.COUP:
			_overthrow_enemies()
		RegimeChange.Kind.REVOLT:
			chain_attack.perform()


func _shockwave() -> void:
	var centre := team.active.combatant
	for foe in _battle.registry.hostile_to(centre, centre.position, shockwave_reach):
		var amount := DamageRules.plain_amount(centre, shockwave_damage)
		_battle.dealer.deal(centre, foe, amount, HitReport.Kind.REACTION)
		var away := (foe.position - centre.position) * Vector3(1, 0, 1)
		foe.launched.emit(away.normalized() * shockwave_push)


func _replenish() -> void:
	for member in team.members:
		member.combatant.health.heal(member.combatant.health.maximum * succession_heal)
		member.combatant.energy.gain(succession_energy)


func _overthrow_enemies() -> void:
	for foe in _battle.registry.hostile_to(team.active.combatant):
		foe.statuses.apply(overthrown, team.active.combatant)
