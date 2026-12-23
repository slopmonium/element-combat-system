class_name RedactionShow
extends BurstShow
## Isolde's ultimate strikes her foes from the record: the world turns to ink on paper, lines
## of writing circle them, one long stroke crosses them out, and with the book it all closes.

const VIOLET := Color("7a3cf0")
const DEEP := Color("1d0a45")
const QUILL_HAND := &"hand_r"
## Seconds in which all colours come back.
const CLEARING := 0.24
## Seconds for which a blow turns the picture into its negative.
const NEGATIVE := 0.07
## Seconds from crossing out one foe to the next, and for all of them at most.
const BEAT := 0.11
const ALL_CROSSED := 0.36

@export_group("Moments")
## The paper begins to spread.
@export var ink := 0.10
## The writing begins.
@export var writing := 0.12
## The quill lights up as she draws it from her hair.
@export var quill := 0.60
## The long stroke begins, and how long she takes for it.
@export var stroke := 1.35
@export var stroke_seconds := 0.12
## The stroke breaks up, and bars begin to cross out her foes.
@export var bars := 1.64

var _wash := InkWash.new()
var _coil := WrittenRibbon.new(Vector2(0.7, 2.5), Vector2(0.15, 1.5), 1.75, 1, 0.34)
var _rings: Array[WrittenRibbon] = []
var _stroke := InkStroke.new(3.0, 1.4, 1.05, 176.0, VIOLET)
var _quill := LightQuill.new(VIOLET.lightened(0.15), DEEP)
var _crossed: Array[RedactionBars] = []


## The materials of everything in the world. That of the paper is laid over the picture.
static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([WrittenRibbon.WRITING, InkStroke.INK])


func _set_up() -> void:
	var reach := performance.reach
	_rings = [ # They leave room at the height of the stroke.
		WrittenRibbon.new(Vector2.ONE * reach, Vector2.ONE * 0.45, 1.0, 1, 0.75),
		WrittenRibbon.new(Vector2.ONE * reach * 0.86, Vector2.ONE * 2.9, 1.0, 1, 0.66),
		WrittenRibbon.new(Vector2.ONE * reach * 0.62, Vector2.ONE * 4.0, 1.0, 1, 0.54),
	]
	for piece: Node in [_wash, _coil, _stroke, _quill] + _rings:
		add_child(piece)
	for piece: WrittenRibbon in [_coil] + _rings:
		piece.with(&"color", VIOLET).with(&"deep", DEEP)
		piece.global_transform = Transform3D(performance.ground.basis, performance.centre)
	_leave_out(ActorVisual.of(performance.actor))
	_coil.global_transform = performance.ground
	_stroke.global_transform = performance.ground


## She keeps her colours on the paper.
func _leave_out(figure: Node) -> void:
	var mask := FigureMask.new(figure)
	add_child(mask)
	_wash.keep(mask)


func _show_moment(seconds: float, strength: float) -> void:
	var strike := performance.strike
	var torn := maxf(ShowPiece.share(seconds, strike, strike + 0.30), 1.0 - strength)
	var cleared := maxf(ShowPiece.share(seconds, strike + NEGATIVE, strike + NEGATIVE + CLEARING), 1.0 - strength)
	_wash.show_moment(ShowPiece.share(seconds, ink, ink + 0.42), cleared, _is_struck(seconds, stroke + stroke_seconds * 0.5) or _is_struck(seconds, strike))
	_show_writing(seconds, strike, 1.0 - strength)
	_stroke.show_moment(ShowPiece.share(seconds, stroke, stroke + stroke_seconds), maxf(torn, ShowPiece.share(seconds, bars, bars + 0.3)))
	_show_quill(seconds, strike, strength)
	_show_bars(seconds, torn)
	_throw_effects(strike)


func _show_writing(seconds: float, strike: float, lost: float) -> void:
	_coil.show_moment(ShowPiece.share(seconds, writing, writing + 0.65), maxf(lost, ShowPiece.share(seconds, stroke, stroke + 0.2)))
	for index in _rings.size():
		var begun := writing + 0.25 + index * 0.12
		_rings[index].show_moment(ShowPiece.share(seconds, begun, begun + 0.8), maxf(lost, ShowPiece.share(seconds, strike + 0.02, strike + 0.35)))
		# They close in as the book snaps shut.
		var closing := 1.0 - 0.75 * pow(ShowPiece.share(seconds, strike - 0.06, strike + 0.3), 2.0)
		_rings[index].scale = Vector3(closing, 1.0, closing)
		_rings[index].rotation.y = performance.ground.basis.get_euler().y + seconds * (0.35 if index % 2 == 0 else -0.45)


func _show_quill(seconds: float, strike: float, strength: float) -> void:
	_quill.visible = seconds >= quill and seconds < strike
	_quill.with(&"formed", ShowPiece.share(seconds, quill, quill + 0.14))
	_quill.with(&"gone", maxf(1.0 - strength, ShowPiece.share(seconds, stroke + stroke_seconds + 0.1, stroke + stroke_seconds + 0.35)))
	var hand := performance.joint(QUILL_HAND).origin
	var lean := performance.ground.basis * Basis.from_euler(Vector3(0.45, 0.0, -0.45))
	_quill.global_transform = Transform3D(lean, hand + lean * Vector3(0.0, -0.10, -0.05))


## Whoever is there when the first bar falls is crossed out.
func _show_bars(seconds: float, torn: float) -> void:
	if _has_come(bars):
		for foe in performance.foes():
			var crossed := RedactionBars.new(foe.body as Actor, VIOLET)
			add_child(crossed)
			_crossed.append(crossed)
	for index in _crossed.size():
		_crossed[index].show_moment(seconds - bars - minf(index * BEAT, ALL_CROSSED), torn)


## Whether a blow has only just landed.
static func _is_struck(seconds: float, blow: float) -> bool:
	return seconds >= blow and seconds < blow + NEGATIVE


func _throw_effects(strike: float) -> void:
	if not _has_come(strike):
		return
	effects.ring(performance.centre, performance.reach * 1.2, VIOLET, 1.2, 0.35)
	effects.pillar(performance.centre, 1.6, VIOLET, DEEP, 1.4)
	for foe in performance.foes():
		effects.shards(foe.position + Vector3.UP, 4.2, DEEP, 1.3)
		effects.star(foe.position + Vector3.UP, 3.0, VIOLET, 0.75)
