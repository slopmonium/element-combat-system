class_name Ordeal
extends RefCounted
## What a fighter has been through lately.

## Hits further back than this many seconds are forgotten.
const MEMORY := 10.0

var _combatant: Combatant
var _clock := 0.0
var _hits: Array[float] = []


func _init(combatant: Combatant) -> void:
	_combatant = combatant
	combatant.hit_taken.connect(_on_hit_taken)


func advance(delta: float) -> void:
	_clock += delta
	while not _hits.is_empty() and _clock - _hits[0] > MEMORY:
		_hits.pop_front()


func hits_within(seconds: float) -> int:
	return _hits.filter(func(moment: float) -> bool: return _clock - moment <= seconds).size()


func health_left() -> float:
	return _combatant.health.ratio()


## Only blows count, not what bleeds or burns.
func _on_hit_taken(report: HitReport) -> void:
	if report.kind == HitReport.Kind.HIT:
		_hits.append(_clock)
