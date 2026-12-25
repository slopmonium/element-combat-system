class_name Ordeal
extends RefCounted
## What a fighter has been through lately.

## What lies further back than this many seconds is forgotten.
const MEMORY := 10.0
## Whoever falls further away than this many metres is not missed.
const SIGHT := 25.0

var _combatant: Combatant
var _clock := 0.0
var _hits: Array[float] = []
var _losses: Array[float] = []


func _init(combatant: Combatant, dealer: DamageDealer) -> void:
	_combatant = combatant
	combatant.hit_taken.connect(_on_hit_taken)
	dealer.dealt.connect(_on_dealt)


func advance(delta: float) -> void:
	_clock += delta
	for moments: Array[float] in [_hits, _losses]:
		while not moments.is_empty() and _clock - moments[0] > MEMORY:
			moments.pop_front()


func hits_within(seconds: float) -> int:
	return _since(_hits, seconds)


## How many companions fell near it.
func losses_within(seconds: float) -> int:
	return _since(_losses, seconds)


func health_left() -> float:
	return _combatant.health.ratio()


func _since(moments: Array[float], seconds: float) -> int:
	return moments.filter(func(moment: float) -> bool: return _clock - moment <= seconds).size()


## Only blows count, not what bleeds or burns.
func _on_hit_taken(report: HitReport) -> void:
	if report.kind == HitReport.Kind.HIT:
		_hits.append(_clock)


func _on_dealt(report: HitReport) -> void:
	var fallen := report.victim
	if report.defeated and fallen != _combatant and fallen.faction == _combatant.faction and fallen.position.distance_to(_combatant.position) <= SIGHT:
		_losses.append(_clock)
