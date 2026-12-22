class_name PartyPanel
extends VBoxContainer
## The team's portraits.

@export var team: Team
@export var devices: DeviceMonitor

var _slots: Array[PartySlot] = []


func _ready() -> void:
	team.assembled.connect(_rebuild)
	team.swapped.connect(func(_from: Actor, _to: Actor) -> void: _refresh())
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _refresh())


func _rebuild() -> void:
	for slot in _slots:
		slot.queue_free()
	_slots.clear()
	for index in team.members.size():
		var slot := PartySlot.new(team.members[index], index)
		add_child(slot)
		_slots.append(slot)
	_refresh()


func _refresh() -> void:
	for index in _slots.size():
		_slots[index].is_active = _slots[index].member == team.active
		_slots[index].prompt = InputPrompts.label(PlayerInput.SWAP_SLOTS[index], devices.current)
