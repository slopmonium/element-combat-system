class_name SharedPain
extends RefCounted
## Spills damage onto the companions of a victim caught in a Feud.

const REACH := 7.0

var _dealer: DamageDealer
var _registry: CombatantRegistry


func _init(dealer: DamageDealer, registry: CombatantRegistry) -> void:
	_dealer = dealer
	_registry = registry
	_dealer.dealt.connect(_on_dealt)


func _on_dealt(report: HitReport) -> void:
	if report.kind == HitReport.Kind.SHARED:
		return
	var share := report.victim.stats.value(Stat.Id.SHARED_PAIN)
	if share <= 0.0:
		return
	for companion in _registry.companions_of(report.victim, REACH):
		_dealer.deal(report.attacker, companion, report.amount * share, HitReport.Kind.SHARED)
