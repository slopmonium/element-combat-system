class_name PartySlot
extends Control
## One team member's portrait: emblem, name, health, energy. Tapping it swaps.

const HEIGHT := 58.0

var member: Actor
var is_active := false
var prompt := ""

var _action: StringName


func _init(actor: Actor, index: int) -> void:
	member = actor
	_action = PlayerInput.SWAP_SLOTS[index]
	custom_minimum_size = Vector2(196, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventScreenTouch:
		return
	var touch := event as InputEventScreenTouch
	if touch.pressed and Rect2(Vector2.ZERO, size).has_point(make_input_local(touch).position):
		Input.action_press(_action)
		Input.action_release.call_deferred(_action)
		get_viewport().set_input_as_handled()


func _draw() -> void:
	if not is_instance_valid(member) or member.combatant.health == null:
		return
	var combatant := member.combatant
	var color := EmblemCatalog.color_of(combatant.emblem)
	var medal := Vector2(size.x - 28.0, HEIGHT / 2.0)
	var alive := combatant.is_alive()
	var plate := Rect2(12, 7, size.x - 40.0, HEIGHT - 14.0)
	draw_rect(plate, Color(UiStyle.INK, 0.8 if is_active else 0.5))
	if is_active:
		draw_rect(Rect2(plate.position, Vector2(4, plate.size.y)), color)
	UiStyle.draw_medallion(self, combatant.emblem, medal, 25.0, not alive)
	var charge := combatant.energy.current / combatant.energy.maximum
	if alive and charge > 0.0:
		draw_arc(medal, 25.0, -PI / 2.0, -PI / 2.0 + TAU * charge, 36, UiStyle.ENERGY, 3.5, true)
	var text := UiStyle.PARCHMENT if alive else UiStyle.FADED
	draw_string(UiStyle.STRONG, Vector2(24, 28), combatant.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, text)
	if prompt:
		draw_string(UiStyle.BODY, Vector2(size.x - 82, 28), prompt, HORIZONTAL_ALIGNMENT_RIGHT, 24, 16, UiStyle.FADED)
	UiStyle.draw_bar(self, Rect2(24, 36, size.x - 82.0, 6), combatant.health.ratio(), UiStyle.HEALTH_PLAYER)
