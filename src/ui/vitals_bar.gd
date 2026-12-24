class_name VitalsBar
extends Control
## The fielded character's health, shield, energy, mark and conditions.

var team: Team

var _repainter := Repainter.new()


func _process(_delta: float) -> void:
	if team.active == null or team.active.combatant.health == null:
		return
	var combatant := team.active.combatant
	var health := combatant.health
	_repainter.keep(self, [combatant.display_name, health.current, health.maximum, health.shield, combatant.energy.current, combatant.energy.maximum, combatant.marks.emblem, combatant.statuses.active()])


func _draw() -> void:
	if team.active == null or team.active.combatant.health == null:
		return
	var combatant := team.active.combatant
	var card := Rect2(0, size.y - 58.0, size.x, 58)
	ArcanePaint.card(self, card)
	var left := card.position.x + 14.0
	var right := card.end.x - 14.0
	var line := card.position.y + 17.0
	ArcanePaint.icon(self, Icons.HEALTH, Vector2(left + 7.0, line), 14.0, Arcane.HEALTH)
	ArcanePaint.text(self, Arcane.SANS, Vector2(left + 20.0, line), combatant.display_name, 13, Arcane.MUTED_FOREGROUND)
	var health := combatant.health
	var numbers := "%d / %d" % [ceili(health.current), int(health.maximum)]
	var used := ArcanePaint.text(self, Arcane.MONO, Vector2(right, line), numbers, 13, Arcane.FOREGROUND, ArcanePaint.RIGHT)
	if health.shield > 0.0:
		_draw_shield(Vector2(right - used - 14.0, line), health.shield)
	var bar := Rect2(left, card.position.y + 30.0, right - left, 8)
	ArcanePaint.bar(self, bar, health.ratio(), Arcane.HEALTH)
	if health.shield > 0.0:
		ArcanePaint.bar(self, bar, minf(health.shield / health.maximum, 1.0), Color(Arcane.RARE, 0.85), Color.TRANSPARENT)
	ArcanePaint.bar(self, Rect2(left, bar.end.y + 5.0, right - left, 4), combatant.energy.current / combatant.energy.maximum, Arcane.MANA)
	_draw_conditions(combatant, card)


func _draw_shield(right_middle: Vector2, amount: float) -> void:
	var width := ArcanePaint.text(self, Arcane.MONO, right_middle, str(ceili(amount)), 13, Arcane.RARE, ArcanePaint.RIGHT)
	ArcanePaint.icon(self, Icons.SHIELD, right_middle - Vector2(width + 10.0, 0), 13.0, Arcane.RARE)


func _draw_conditions(combatant: Combatant, card: Rect2) -> void:
	if combatant.marks.emblem != Emblem.Id.NONE:
		ArcanePaint.emblem_tile(self, combatant.marks.emblem, Vector2(-26, card.get_center().y), 36.0)
	var left := 0.0
	for status in combatant.statuses.active():
		var color := Arcane.SUCCESS if status.beneficial else Arcane.WARNING
		left += ArcanePaint.pill(self, Vector2(left, card.position.y - 16.0), status.display_name, color) + 6.0
