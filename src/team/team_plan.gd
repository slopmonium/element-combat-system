class_name TeamPlan
extends RefCounted
## A team while it is being put together. It is complete at any time: whoever joins takes the
## chosen place, so there is never one missing.

signal changed

var members: Array[CharacterDefinition] = []
## The place that the next one to be picked takes.
var place := 0
## Who is only looked at in the chosen place, or null.
var tried: CharacterDefinition

var _begun_with: Array[CharacterDefinition] = []
var _past: Array[Dictionary] = []


func begin(team: Array[CharacterDefinition]) -> void:
	members = team.duplicate()
	_begun_with = team.duplicate()
	place = 0
	tried = null
	_past.clear()
	changed.emit()


## The members, with whoever is tried out in their place.
func shown() -> Array[CharacterDefinition]:
	var result := members.duplicate()
	if tried:
		result[place] = tried
	return result


## Whoever is tried out moves to that place.
func choose_place(index: int) -> void:
	place = posmod(index, members.size())
	changed.emit()


## Members only show their place. Anyone else takes the chosen one.
func pick(character: CharacterDefinition) -> void:
	if character in members:
		tried = null
		choose_place(members.find(character))
		return
	_remember()
	members[place] = character
	tried = null
	changed.emit()


## Null, or a member, ends the trial.
func try_out(character: CharacterDefinition) -> void:
	var wanted: CharacterDefinition = null if character in members else character
	if wanted != tried:
		tried = wanted
		changed.emit()


## Trades places with the one [param step] places further. The choice moves along.
func move(step: int) -> void:
	_remember()
	var to := posmod(place + step, members.size())
	var other := members[to]
	members[to] = members[place]
	members[place] = other
	place = to
	tried = null
	changed.emit()


func can_undo() -> bool:
	return not _past.is_empty()


func undo() -> void:
	if not can_undo():
		return
	var before: Dictionary = _past.pop_back()
	members.assign(before.members)
	place = before.place
	tried = null
	changed.emit()


## Whether it differs from the team it began with, in who or in which order.
func is_different() -> bool:
	return members != _begun_with


func _remember() -> void:
	_past.append({members = members.duplicate(), place = place})
