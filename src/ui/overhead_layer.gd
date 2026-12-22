class_name OverheadLayer
extends Control
## Plates above enemies: health, the emblem they hold, the mark on them, conditions.

const WIDTH := 84.0
const FADE_DISTANCE := 30.0

@export var battle: Battle


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for combatant in battle.registry.all():
		if combatant.faction == Faction.Id.ENEMY and combatant.is_alive():
			_draw_plate(camera, combatant)


func _draw_plate(camera: Camera3D, combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	var above := actor.get_global_transform_interpolated().origin + Vector3.UP * (actor.definition.height + 0.45)
	if camera.is_position_behind(above) or camera.global_position.distance_to(above) > FADE_DISTANCE:
		return
	var at := camera.unproject_position(above)
	var bar := Rect2(at.x - WIDTH / 2.0, at.y, WIDTH, 7)
	var tamed := combatant.allegiance() == Faction.Id.PLAYER
	UiStyle.draw_bar(self, bar, combatant.health.ratio(), UiStyle.HEALTH_PLAYER if tamed else UiStyle.HEALTH)
	if combatant.health.shield > 0.0:
		draw_rect(Rect2(bar.position, Vector2(WIDTH * minf(combatant.health.shield / combatant.health.maximum, 1.0), 3)), UiStyle.SHIELD)
	UiStyle.draw_medallion(self, combatant.emblem, bar.position + Vector2(-13, 3.5), 11.0)
	_draw_mark(combatant, at + Vector2(0, -24))
	_draw_announcement(actor, at + Vector2(0, -52))
	var names := combatant.statuses.active().map(func(status: StatusDefinition) -> String: return status.display_name)
	if not names.is_empty():
		UiStyle.draw_centred(self, UiStyle.STRONG, at + Vector2(0, 19), ", ".join(names), 15, UiStyle.PARCHMENT, 5)


## The mark, with a ring that empties as it fades.
func _draw_mark(combatant: Combatant, at: Vector2) -> void:
	var mark := combatant.marks
	if mark.emblem == Emblem.Id.NONE:
		return
	var color := EmblemCatalog.color_of(mark.emblem)
	draw_circle(at, 17.0, UiStyle.INK, true, -1.0, true)
	draw_arc(at, 15.5, -PI / 2.0, -PI / 2.0 + TAU * mark.time_left / MarkSlot.DURATION, 28, color, 3.0, true)
	EmblemGlyph.draw(self, mark.emblem, at, 9.5, color)


func _draw_announcement(actor: Actor, at: Vector2) -> void:
	if not actor.abilities.is_busy() or not actor.abilities.current.ability.announced:
		return
	var ability := actor.abilities.current.ability
	var color := EmblemCatalog.color_of(actor.combatant.emblem).lightened(0.2)
	UiStyle.draw_centred(self, UiStyle.STRONG, at, ability.display_name, 18, color)
	UiStyle.draw_bar(self, Rect2(at.x - 34, at.y + 12, 68, 4), actor.abilities.elapsed / ability.duration, color)
