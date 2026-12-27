class_name OverheadLayer
extends Control
## Plates above enemies: health, the emblem they hold, the mark on them, conditions.

const WIDTH := 84.0
const FADE_DISTANCE := 30.0

var battle: Battle


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for combatant in battle.registry.all():
		if combatant.faction == Faction.Id.ENEMY and combatant.is_alive() and combatant.on_field and not combatant.calm:
			_draw_plate(camera, combatant)


func _draw_plate(camera: Camera3D, combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	var above := actor.get_global_transform_interpolated().origin + Vector3.UP * (combatant.stature() + 0.45)
	if camera.is_position_behind(above) or camera.global_position.distance_to(above) > FADE_DISTANCE:
		return
	var at := camera.unproject_position(above)
	var bar := Rect2(at.x - WIDTH / 2.0, at.y, WIDTH, 6)
	var tamed := combatant.allegiance() == Faction.Id.PLAYER
	ArcanePaint.box(self, bar.grow(2.0), Color(Arcane.BACKGROUND, 0.75), Color.TRANSPARENT, 5, 0)
	ArcanePaint.bar(self, bar, combatant.health.ratio(), Arcane.SUCCESS if tamed else Arcane.HEALTH)
	if combatant.health.shield > 0.0:
		ArcanePaint.bar(self, bar, minf(combatant.health.shield / combatant.health.maximum, 1.0), Color(Arcane.RARE, 0.85), Color.TRANSPARENT)
	if combatant.shell:
		_draw_shell(combatant.shell, bar)
	if combatant.emblem != Emblem.Id.NONE:
		ArcanePaint.emblem_tile(self, combatant.emblem, bar.position + Vector2(-15, 3), 22.0)
	_draw_mark(combatant, at + Vector2(0, -26))
	_draw_announcement(actor, at + Vector2(0, -56))
	_draw_conditions(combatant, at + Vector2(0, 20))


## What has to break first is a bar of its own on top.
func _draw_shell(shell: OuterShell, health: Rect2) -> void:
	var bar := Rect2(health.position - Vector2(0, 9), Vector2(health.size.x, 5))
	ArcanePaint.box(self, bar.grow(2.0), Color(Arcane.BACKGROUND, 0.75), Color.TRANSPARENT, 5, 0)
	ArcanePaint.bar(self, bar, shell.ratio(), Arcane.FOREGROUND)


## The mark, with a ring that empties as it fades.
func _draw_mark(combatant: Combatant, at: Vector2) -> void:
	var mark := combatant.marks
	if mark.emblem == Emblem.Id.NONE:
		return
	var color := EmblemCatalog.color_of(mark.emblem)
	draw_circle(at, 17.0, Color(Arcane.CARD, 0.92), true, -1.0, true)
	draw_circle(at, 15.5, Color(color, 0.25), false, 3.0, true)
	draw_arc(at, 15.5, -PI / 2.0, -PI / 2.0 + TAU * mark.time_left / MarkSlot.DURATION, 28, color, 3.0, true)
	EmblemGlyph.draw(self, mark.emblem, at, 9.0, color)


func _draw_announcement(actor: Actor, at: Vector2) -> void:
	if not actor.abilities.is_busy() or not actor.abilities.current.ability.announced:
		return
	var ability := actor.abilities.current.ability
	var color := EmblemCatalog.color_of(actor.combatant.emblem)
	ArcanePaint.text(self, Arcane.SANS_STRONG, at, ability.display_name, 16, color.lightened(0.25), ArcanePaint.CENTRE, 6)
	ArcanePaint.bar(self, Rect2(at.x - 34, at.y + 12, 68, 4), actor.abilities.elapsed / ability.duration, color)


func _draw_conditions(combatant: Combatant, at: Vector2) -> void:
	var names := combatant.statuses.active().map(func(status: StatusDefinition) -> String: return status.display_name)
	if not names.is_empty():
		ArcanePaint.text(self, Arcane.SANS_STRONG, at, ", ".join(names), 13, Arcane.FOREGROUND, ArcanePaint.CENTRE, 5)
