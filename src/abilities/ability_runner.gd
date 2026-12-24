class_name AbilityRunner
extends Node
## Plays one ability at a time: advances its clock, fires cues, exposes its windows.

signal started(use: AbilityUse)
signal finished(ability: AbilityDefinition)
signal interrupted(ability: AbilityDefinition)
signal parry_window_opened

var current: AbilityUse
var elapsed := 0.0

var _next_cue := 0
var _cues: Array[AbilityCue] = []


func is_busy() -> bool:
	return current != null


func can_cancel() -> bool:
	return current == null or elapsed >= current.ability.cancel_time


func in_parry_window() -> bool:
	return current != null and _within(current.ability.parry_from, current.ability.parry_until)


func is_invulnerable() -> bool:
	return current != null and _within(current.ability.invulnerable_from, current.ability.invulnerable_until)


func is_lunging() -> bool:
	return current != null and _within(current.ability.lunge_start, current.ability.lunge_end)


func start(use: AbilityUse) -> void:
	interrupt()
	current = use
	elapsed = 0.0
	_next_cue = 0
	_cues = use.ability.cues.duplicate()
	_cues.sort_custom(func(a: AbilityCue, b: AbilityCue) -> bool: return a.time < b.time)
	started.emit(use)


func interrupt() -> void:
	if current == null:
		return
	var use := current
	current = null
	use.ended.emit()
	interrupted.emit(use.ability)


func advance(delta: float) -> void:
	if current == null:
		return
	var use := current
	var before := elapsed
	elapsed += delta
	if use.ability.can_be_parried() and before < use.ability.parry_from and in_parry_window():
		parry_window_opened.emit()
	while _next_cue < _cues.size() and _cues[_next_cue].time <= elapsed:
		var cue := _cues[_next_cue]
		_next_cue += 1
		cue.fire(use)
		if current != use:
			return # The cue's consequences ended this ability.
	if elapsed >= use.ability.duration:
		current = null
		use.ended.emit()
		finished.emit(use.ability)


func _within(from: float, until: float) -> bool:
	return elapsed >= from and elapsed < until
