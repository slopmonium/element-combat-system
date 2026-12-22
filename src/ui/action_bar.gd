class_name ActionBar
extends Node
## Feeds the fielded character's cooldowns and energy to the action buttons, and shows
## only the ones the current device needs.

@export var team: Team
@export var devices: DeviceMonitor
@export var skill: ActionButton
@export var ultimate: ActionButton
## Shown on touch only, since other devices have real buttons for them.
@export var touch_only: Array[Control] = []


func _ready() -> void:
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _match_device())
	_match_device()


func _process(_delta: float) -> void:
	if team.active == null:
		return
	var kit := team.active.definition as CharacterDefinition
	var color := EmblemCatalog.color_of(kit.emblem)
	for button: ActionButton in [skill, ultimate]:
		button.accent = color
		button.emblem = kit.emblem
	_show_cooldown(skill, kit.skill)
	_show_cooldown(ultimate, kit.ultimate)
	ultimate.charge = team.active.combatant.energy.current / kit.ultimate.energy_cost


func _show_cooldown(button: ActionButton, ability: AbilityDefinition) -> void:
	button.cooldown_left = team.active.cooldowns.left(ability)
	button.cooldown_ratio = button.cooldown_left / maxf(ability.cooldown, 0.01)


func _match_device() -> void:
	var is_touch := devices.current == DeviceMonitor.Device.TOUCH
	for control in touch_only:
		control.visible = is_touch
	skill.prompt = InputPrompts.label(skill.action, devices.current)
	ultimate.prompt = InputPrompts.label(ultimate.action, devices.current)
