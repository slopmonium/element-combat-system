class_name VitalsBar
extends Control
## The fielded character's health, shield, mark and conditions.

@export var team: Team


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if team.active == null or team.active.combatant.health == null:
		return
	var combatant := team.active.combatant
	var health := combatant.health
	var bar := Rect2(0, size.y - 16.0, size.x, 14)
	UiStyle.draw_bar(self, bar, health.ratio(), UiStyle.HEALTH_PLAYER)
	if health.shield > 0.0:
		var share := minf(health.shield / health.maximum, 1.0)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, 5)), UiStyle.SHIELD)
	UiStyle.draw_centred(self, UiStyle.STRONG, bar.get_center(), "%d / %d" % [ceili(health.current), int(health.maximum)], 15, UiStyle.PARCHMENT, 5)
	if combatant.marks.emblem != Emblem.Id.NONE:
		UiStyle.draw_medallion(self, combatant.marks.emblem, Vector2(-22, bar.get_center().y), 15.0)
	var left := 0.0
	for status in combatant.statuses.active():
		var color := UiStyle.ENERGY if status.beneficial else UiStyle.HEALTH.lightened(0.2)
		draw_string_outline(UiStyle.STRONG, Vector2(left, size.y - 24), status.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 5, UiStyle.INK)
		draw_string(UiStyle.STRONG, Vector2(left, size.y - 24), status.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, color)
		left += UiStyle.STRONG.get_string_size(status.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 14.0
