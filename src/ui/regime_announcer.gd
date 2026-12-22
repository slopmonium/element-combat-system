class_name RegimeAnnouncer
extends Control
## Announces a new ruler, what its law gives, and what the change earned.

const PAYOFFS: Dictionary[RegimeChange.Kind, String] = {
	RegimeChange.Kind.FOUNDING: "Founding: shockwave",
	RegimeChange.Kind.SUCCESSION: "Succession: team healed and energised",
	RegimeChange.Kind.COUP: "Coup: enemies staggered",
	RegimeChange.Kind.REVOLT: "Revolt: chain attack",
}
const DURATION := 3.4

@export var battle: Battle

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
	var color := EmblemCatalog.color_of(_change.current)
	var centre := Vector2(size.x / 2.0, size.y * 0.37)
	var spread := 0.6 + 0.4 * smoothstep(0.0, 0.3, _age)
	_draw_ribbon(centre, spread, shown)
	EmblemGlyph.draw(self, _change.current, centre - Vector2(0, 58), 24.0, Color(color, shown))
	UiStyle.draw_centred(self, UiStyle.DISPLAY, centre, "%s rules" % EmblemCatalog.name_of(_change.current), 64, Color(color.lightened(0.15), shown), 10)
	var by_player := _change.credited == Faction.Id.PLAYER
	var outcome := PAYOFFS[_change.kind()] if by_player else "The enemy brought this about. No reward."
	UiStyle.draw_centred(self, UiStyle.STRONG, centre + Vector2(0, 46), outcome, 22, Color(UiStyle.PARCHMENT, shown))
	var law := battle.rules.laws.law_of(_change.current)
	UiStyle.draw_centred(self, UiStyle.BODY, centre + Vector2(0, 73), "Followers: %s" % law.description, 19, Color(UiStyle.PARCHMENT, shown * 0.85))


func _draw_ribbon(centre: Vector2, spread: float, shown: float) -> void:
	var half := Vector2(size.x * 0.36 * spread, 58)
	var solid := Color(UiStyle.INK, 0.72 * shown)
	var clear := Color(UiStyle.INK, 0.0)
	var middle := centre + Vector2(0, 26)
	for side: float in [-1.0, 1.0]:
		draw_polygon(
			[middle - Vector2(0, half.y), middle + Vector2(half.x * side, -half.y), middle + Vector2(half.x * side, half.y), middle + Vector2(0, half.y)],
			[solid, clear, clear, solid]
		)
