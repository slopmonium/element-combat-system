class_name RegimeAnnouncer
extends Control
## Announces a new ruler, what its law gives, and what the change earned.

const NAMES: Dictionary[RegimeChange.Kind, String] = {
	RegimeChange.Kind.FOUNDING: "Founding",
	RegimeChange.Kind.SUCCESSION: "Succession",
	RegimeChange.Kind.COUP: "Coup",
	RegimeChange.Kind.REVOLT: "Revolt",
}
const PAYOFFS: Dictionary[RegimeChange.Kind, String] = {
	RegimeChange.Kind.FOUNDING: "A shockwave clears the ground",
	RegimeChange.Kind.SUCCESSION: "Your team is healed and energised",
	RegimeChange.Kind.COUP: "Every enemy staggers",
	RegimeChange.Kind.REVOLT: "Chain attack",
}
const DURATION := 3.4

var battle: Battle

var _change: RegimeChange
var _age := INF


func _ready() -> void:
	battle.compass.regime_changed.connect(_on_regime_changed)


func _process(delta: float) -> void:
	if _age <= DURATION:
		_age += delta
		queue_redraw()


func _on_regime_changed(change: RegimeChange) -> void:
	_change = change
	_age = 0.0


func _draw() -> void:
	if _change == null or _age > DURATION:
		return
	var shown := smoothstep(0.0, 0.18, _age) * (1.0 - smoothstep(DURATION - 0.7, DURATION, _age))
	var centre := Vector2(size.x / 2.0, size.y * 0.32)
	var spread := 0.6 + 0.4 * smoothstep(0.0, 0.35, _age)
	_draw_ribbon(centre, spread, shown)
	var color := EmblemCatalog.color_of(_change.current)
	EmblemGlyph.draw(self, _change.current, centre - Vector2(0, 84), 20.0, Color(color, shown))
	_draw_line(Arcane.EYEBROW, centre - Vector2(0, 46), NAMES[_change.kind()].to_upper(), 13, Color(Arcane.PRIMARY, shown))
	_draw_line(Arcane.DISPLAY, centre, "%s rules" % EmblemCatalog.name_of(_change.current), 54, Color(Arcane.FOREGROUND, shown))
	ArcanePaint.ornament(self, centre + Vector2(0, 40), 250.0 * spread, color, shown)
	var by_player := _change.credited == Faction.Id.PLAYER
	var outcome := PAYOFFS[_change.kind()] if by_player else "The enemy brought this about. No reward."
	_draw_line(Arcane.SANS_STRONG, centre + Vector2(0, 66), outcome, 18, Color(Arcane.FOREGROUND, shown))
	var law := battle.rules.laws.law_of(_change.current)
	_draw_line(Arcane.SANS, centre + Vector2(0, 91), "Followers: %s" % law.description, 15, Color(Arcane.MUTED_FOREGROUND.lightened(0.25), shown))


func _draw_line(font: Font, at: Vector2, content: String, text_size: int, color: Color) -> void:
	ArcanePaint.text(self, font, at, content, text_size, color, ArcanePaint.CENTRE, 4)


func _draw_ribbon(centre: Vector2, spread: float, shown: float) -> void:
	var half := Vector2(size.x * 0.42 * spread, 104)
	var solid := Color(Arcane.BACKGROUND, 0.72 * shown)
	var clear := Color(Arcane.BACKGROUND, 0.0)
	var middle := centre + Vector2(0, 18)
	for side: float in [-1.0, 1.0]:
		draw_polygon(
			[middle - Vector2(0, half.y), middle + Vector2(half.x * side, -half.y), middle + Vector2(half.x * side, half.y), middle + Vector2(0, half.y)],
			[solid, clear, clear, solid]
		)
