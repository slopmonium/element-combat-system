class_name PartySlot
extends Control
## One team member's portrait: emblem, name, health, energy. Tapping it swaps.

const HEIGHT := 56.0
const TILE := 40.0

var member: Actor
var is_active := false
var prompt := ""

var _action: StringName
var _repainter := Repainter.new()


func _init(actor: Actor, index: int) -> void:
	member = actor
	_action = PlayerInput.SWAP_SLOTS[index]
	custom_minimum_size = Vector2(196, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	if not is_instance_valid(member) or member.combatant.health == null:
		return
	var combatant := member.combatant
	_repainter.keep(self, [combatant.is_alive(), combatant.emblem, combatant.health.ratio(), combatant.energy.current, combatant.energy.maximum, is_active, prompt])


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
	var alive := combatant.is_alive()
	var card := Rect2(0.0 if is_active else 14.0, 1, size.x - (0.0 if is_active else 14.0), HEIGHT - 2.0)
	ArcanePaint.card(self, card, Color(Arcane.PRIMARY, 0.8) if is_active else Arcane.BORDER)
	var tile := Vector2(card.end.x - 8.0 - TILE / 2.0, card.get_center().y)
	ArcanePaint.emblem_tile(self, combatant.emblem, tile, TILE, not alive)
	var left := card.position.x + 12.0
	var right := tile.x - TILE / 2.0 - 10.0
	var ink := Arcane.FOREGROUND if alive else Arcane.MUTED_FOREGROUND
	ArcanePaint.text(self, Arcane.SANS_STRONG, Vector2(left, 17), combatant.display_name, 15, ink)
	if prompt:
		ArcanePaint.key(self, Vector2(right - 9.0, 17), prompt, 11)
	ArcanePaint.bar(self, Rect2(left, 32, right - left, 6), combatant.health.ratio(), Arcane.HEALTH)
	ArcanePaint.bar(self, Rect2(left, 42, right - left, 4), combatant.energy.current / combatant.energy.maximum, Arcane.MANA)
