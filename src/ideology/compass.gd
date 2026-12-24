class_name Compass
extends RefCounted
## The marker both factions push around the wheel, and who rules because of it.

signal moved(position: Vector2)
signal regime_changed(change: RegimeChange)
signal regime_fell(previous: Emblem.Id)

var ruler: Emblem.Id = Emblem.Id.NONE
var position: Vector2:
	get:
		return _shares[Faction.Id.PLAYER] + _shares[Faction.Id.ENEMY]

var _tuning: CompassTuning
## Each faction's part of the marker's position, which is how a change is credited.
var _shares: Dictionary[Faction.Id, Vector2] = {
	Faction.Id.PLAYER: Vector2.ZERO,
	Faction.Id.ENEMY: Vector2.ZERO,
}
var _remembered: Emblem.Id = Emblem.Id.NONE
var _memory_left := 0.0


func _init(tuning: CompassTuning) -> void:
	_tuning = tuning


func push(emblem: Emblem.Id, amount: float, faction: Faction.Id) -> void:
	_shares[faction] += Emblem.direction(emblem) * amount
	var reach := position.length()
	if reach > 1.0:
		_scale_shares(1.0 / reach)
	_update_ruler()
	moved.emit(position)


## Back to the centre, as if nothing had happened: nobody rules, and nobody is remembered.
func clear() -> void:
	for faction in _shares:
		_shares[faction] = Vector2.ZERO
	if ruler != Emblem.Id.NONE:
		_depose()
	_remembered = Emblem.Id.NONE
	_memory_left = 0.0
	moved.emit(position)


func advance(delta: float) -> void:
	if ruler == Emblem.Id.NONE and _memory_left > 0.0:
		_memory_left -= delta
		if _memory_left <= 0.0:
			_remembered = Emblem.Id.NONE
	if position.is_zero_approx():
		return
	_scale_shares(exp(-_tuning.decay_rate * delta))
	_update_ruler()
	moved.emit(position)


func _scale_shares(factor: float) -> void:
	for faction in _shares:
		_shares[faction] *= factor


func _update_ruler() -> void:
	var challenger := Emblem.nearest(position)
	if challenger != ruler and position.length() >= _tuning.claim_threshold:
		_crown(challenger)
	elif ruler != Emblem.Id.NONE and _hold_on(ruler) < _tuning.release_threshold:
		_depose()


func _hold_on(emblem: Emblem.Id) -> float:
	return position.dot(Emblem.direction(emblem))


func _crown(emblem: Emblem.Id) -> void:
	var previous := ruler if ruler != Emblem.Id.NONE else _remembered
	ruler = emblem
	_remembered = Emblem.Id.NONE
	_memory_left = 0.0
	regime_changed.emit(RegimeChange.new(previous, emblem, _main_contributor(emblem)))


func _depose() -> void:
	_remembered = ruler
	_memory_left = _tuning.interregnum_memory
	ruler = Emblem.Id.NONE
	regime_fell.emit(_remembered)


func _main_contributor(emblem: Emblem.Id) -> Faction.Id:
	var direction := Emblem.direction(emblem)
	var player_part := _shares[Faction.Id.PLAYER].dot(direction)
	var enemy_part := _shares[Faction.Id.ENEMY].dot(direction)
	return Faction.Id.PLAYER if player_part > enemy_part else Faction.Id.ENEMY
