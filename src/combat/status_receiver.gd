class_name StatusReceiver
extends RefCounted
## Runs the timed conditions on one combatant and feeds their modifiers to its stats.

signal applied(status: StatusDefinition)
signal removed(status: StatusDefinition)
signal ticked(status: StatusDefinition, source: Combatant)


class Entry:
	var status: StatusDefinition
	var source: Combatant
	var left: float
	var until_tick: float


var _stats: StatBlock
var _entries: Dictionary[StringName, Entry] = {}


func _init(stats: StatBlock) -> void:
	_stats = stats


## Applying a status again restarts it.
func apply(status: StatusDefinition, source: Combatant) -> void:
	var entry := Entry.new()
	entry.status = status
	entry.source = source
	entry.left = status.duration
	entry.until_tick = status.tick_interval
	_entries[status.id] = entry
	_stats.set_source(_source_name(status), status.modifiers)
	applied.emit(status)


func remove(id: StringName) -> void:
	var entry: Entry = _entries.get(id)
	if entry == null:
		return
	_entries.erase(id)
	_stats.clear_source(_source_name(entry.status))
	removed.emit(entry.status)


func clear() -> void:
	for id: StringName in _entries.keys():
		remove(id)


func has(id: StringName) -> bool:
	return _entries.has(id)


func suffers(affliction: StatusDefinition.Affliction) -> bool:
	return _entries.values().any(func(entry: Entry) -> bool: return entry.status.afflictions & affliction)


func active() -> Array[StatusDefinition]:
	var result: Array[StatusDefinition] = []
	for entry: Entry in _entries.values():
		result.append(entry.status)
	return result


func break_on_hit() -> void:
	for entry: Entry in _entries.values():
		if entry.status.breaks_on_hit:
			remove(entry.status.id)


func advance(delta: float) -> void:
	for entry: Entry in _entries.values():
		_advance_ticks(entry, delta)
		entry.left -= delta
		if entry.left <= 0.0 and _entries.get(entry.status.id) == entry:
			remove(entry.status.id)


func _advance_ticks(entry: Entry, delta: float) -> void:
	if entry.status.tick_interval <= 0.0:
		return
	entry.until_tick -= delta
	if entry.until_tick <= 0.0:
		entry.until_tick += entry.status.tick_interval
		if is_instance_valid(entry.source):
			ticked.emit(entry.status, entry.source)


static func _source_name(status: StatusDefinition) -> StringName:
	return StringName("status:" + status.id)
