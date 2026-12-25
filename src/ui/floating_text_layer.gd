class_name FloatingTextLayer
extends Control
## Damage numbers and reaction names rising from where they happened.


class Entry:
	var text: String
	var at: Vector3
	var drift: Vector2
	var color: Color
	var size: int
	var font: Font
	var lifetime: float
	var age := 0.0


const MAXIMUM := 48

var battle: Battle

var _entries: Array[Entry] = []


func _ready() -> void:
	battle.dealer.dealt.connect(_on_dealt)
	battle.reactions.reacted.connect(_on_reacted)
	battle.hits.went_through.connect(func(_attacker: Combatant, victim: Combatant) -> void:
		_add("False", victim.heart, EmblemCatalog.color_of(victim.emblem).lightened(0.35), 34, Arcane.DISPLAY, 1.1))
	battle.parried.connect(func(by: Combatant, _attacker: Combatant) -> void:
		_add("Parry", by.position + Vector3.UP * 2.2, Arcane.PRIMARY.lightened(0.25), 38, Arcane.DISPLAY, 0.9))


func _process(delta: float) -> void:
	for entry in _entries:
		entry.age += delta
	_entries = _entries.filter(func(entry: Entry) -> bool: return entry.age < entry.lifetime)
	queue_redraw()


func _draw() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for entry in _entries:
		if camera.is_position_behind(entry.at):
			continue
		var progress := entry.age / entry.lifetime
		var rise := entry.drift * (1.0 - pow(1.0 - progress, 2.0))
		var pop := 1.0 + 0.5 * maxf(1.0 - progress * 7.0, 0.0)
		var color := Color(entry.color, 1.0 - smoothstep(0.65, 1.0, progress))
		ArcanePaint.text(self, entry.font, camera.unproject_position(entry.at) + rise, entry.text, int(entry.size * pop), color, ArcanePaint.CENTRE, 7)


func _on_dealt(report: HitReport) -> void:
	var against_player := report.victim.faction == Faction.Id.PLAYER
	if against_player and not report.victim.on_field:
		return
	var color := Arcane.HEALTH.lightened(0.15) if against_player else Arcane.FOREGROUND
	var number_size := 22
	match report.kind:
		HitReport.Kind.REACTION:
			color = EmblemCatalog.color_of(report.emblem).lightened(0.3)
			number_size = 31
		HitReport.Kind.ECHO, HitReport.Kind.SHARED, HitReport.Kind.BURN, HitReport.Kind.PACK:
			color = EmblemCatalog.color_of(report.emblem).lightened(0.3)
			number_size = 17
		_:
			if report.heavy:
				number_size = 29
			elif report.warded:
				color = Arcane.MUTED_FOREGROUND
				number_size = 17
	var at := report.position + Vector3(randf_range(-0.5, 0.5), randf_range(1.2, 1.8), randf_range(-0.5, 0.5))
	_add(str(roundi(report.amount)), at, color, number_size, Arcane.MONO, 0.75)


func _on_reacted(report: ReactionReport) -> void:
	var color := EmblemCatalog.color_of(report.trigger).lightened(0.2)
	_add(report.definition.display_name, report.position + Vector3.UP * 2.5, color, 40, Arcane.DISPLAY, 1.4)


func _add(text: String, at: Vector3, color: Color, text_size: int, font: Font, lifetime: float) -> void:
	var entry := Entry.new()
	entry.text = text
	entry.at = at
	entry.color = color
	entry.size = text_size
	entry.font = font
	entry.lifetime = lifetime
	entry.drift = Vector2(randf_range(-14, 14), -46)
	_entries.append(entry)
	if _entries.size() > MAXIMUM:
		_entries.remove_at(0)
