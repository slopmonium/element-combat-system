class_name Masquerade
extends RefCounted
## Several who look exactly alike, of whom only one is anybody. Whoever strikes a hollow one is
## shot at, and the others change places. Once the real one is struck, the hollow ones are gone.
## The real one hides among new ones once more when half of their health is lost.

## The real one hides again, and needs as many hollow ones as at first.
signal thinned

## Seconds that the real one reels when they are found.
const REELING := 2.4
## The share of health below which they hide again.
const HALF := 0.5
## New ones may take this long to come. Then the hiding is over with those who are there.
const LONGEST_WAIT := 1.6
const SHOTS := 5
const CHEST := Vector3.UP * 1.2

var _shot: ProjectileDefinition
var _wanted: int
var _battle: Battle
var _writer: Actor
var _copies: Array[Actor] = []
var _is_gathering := false
var _has_hidden_again := false
## What was struck since the last frame, and by whom. An empty one for the real one.
var _struck: Dictionary[Actor, Combatant] = {}
var _is_found := false


## [param wanted] is how many hollow ones there should be. They leave [param shot] behind.
func _init(wanted: int, shot: ProjectileDefinition) -> void:
	_wanted = wanted
	_shot = shot


func enlist(actor: Actor, battle: Battle) -> void:
	if _battle == null:
		_battle = battle
		battle.hits.went_through.connect(_on_went_through)
	actor.tree_exiting.connect(_strike_off.bind(actor))
	if not actor.combatant.hollow:
		_writer = actor
		_has_hidden_again = false
		actor.combatant.hit_taken.connect(_on_writer_struck)
		actor.fell.connect(_undo_copies)
		return
	_copies.append(actor)
	if _is_gathering:
		actor.set_on_field(false)
		if _copies.size() >= _wanted:
			_appear.call_deferred()


func _on_went_through(attacker: Combatant, victim: Combatant) -> void:
	var copy := victim.body as Actor
	if not copy in _copies:
		return
	_undo(copy)
	_struck[copy] = attacker
	_settle_soon()


func _on_writer_struck(_report: HitReport) -> void:
	_is_found = true
	_settle_soon()


## One blow can hit several of them, so it is judged once it has landed on everybody.
func _settle_soon() -> void:
	if _struck.size() + int(_is_found) == 1:
		_settle.call_deferred()


func _settle() -> void:
	var struck := _struck.duplicate()
	var is_found := _is_found
	_struck.clear()
	_is_found = false
	if not _is_there(_writer):
		return
	if is_found:
		_on_found()
		return
	for copy: Actor in struck:
		if is_instance_valid(copy) and is_instance_valid(struck[copy]):
			_shoot_from(copy, struck[copy])
	_change_places()


func _on_found() -> void:
	if not _copies.is_empty():
		_undo_copies()
		_writer.stagger(REELING)
	elif not _has_hidden_again and _writer.combatant.health.ratio() < HALF:
		_hide_again()


func _undo_copies() -> void:
	for copy in _copies.duplicate():
		_undo(copy)


func _undo(copy: Actor) -> void:
	_copies.erase(copy)
	copy.scattered.emit()
	copy.combatant.health.take(INF)


func _shoot_from(copy: Actor, striker: Combatant) -> void:
	var toward := (striker.position - copy.global_position) * Vector3(1, 0, 1)
	toward = Vector3.FORWARD if toward.is_zero_approx() else toward.normalized()
	for index in SHOTS:
		# They fly apart before they turn, which leaves time to dodge.
		var way := toward.rotated(Vector3.UP, TAU * (index + 0.5) / SHOTS)
		_battle.shoot(copy.combatant, _shot, copy.global_position + CHEST + way * 0.4, way, striker)


## Everybody ends up where another one stood, and nobody sees who went where.
func _change_places() -> void:
	var all := _present()
	if all.size() < 2:
		return
	var places := all.map(func(actor: Actor) -> Vector3: return actor.global_position)
	var shift := randi_range(1, all.size() - 1)
	for index in all.size():
		_put(all[index], places[(index + shift) % all.size()])


func _put(actor: Actor, at: Vector3) -> void:
	actor.scattered.emit()
	actor.abilities.interrupt()
	actor.motor.stop()
	actor.global_position = at
	actor.reset_physics_interpolation()
	actor.scattered.emit()


func _hide_again() -> void:
	_has_hidden_again = true
	_is_gathering = true
	_writer.scattered.emit()
	_writer.set_on_field(false)
	_writer.combatant.statuses.clear()
	_writer.combatant.marks.clear()
	_writer.get_tree().create_timer(LONGEST_WAIT, false, true).timeout.connect(_appear)
	thinned.emit()


func _appear() -> void:
	if not _is_gathering:
		return
	_is_gathering = false
	if not _is_there(_writer):
		return
	for actor in _present():
		actor.set_on_field(true)
		# Whoever is hurt less than the others would give the real one away.
		actor.combatant.health.current = _writer.combatant.health.current
		actor.combatant.health.changed.emit()
		actor.scattered.emit()
	_change_places()


func _present() -> Array[Actor]:
	var all: Array[Actor] = [_writer]
	all.append_array(_copies)
	return all


func _strike_off(actor: Actor) -> void:
	_copies.erase(actor)
	if actor == _writer:
		_writer = null
		_is_gathering = false


static func _is_there(actor: Actor) -> bool:
	return actor != null and is_instance_valid(actor) and actor.combatant.is_alive()
