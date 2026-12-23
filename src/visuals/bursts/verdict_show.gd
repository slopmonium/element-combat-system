class_name VerdictShow
extends BurstShow
## Verity's ultimate holds court: pillars of light rise around her foes, and a sword as tall as
## a tower falls together with her.

const GOLD := Color("ffb52e")
const DEEP := Color("8a3a06")
const SEAL := preload("res://assets/shaders/effects/zone.gdshader")
## From the middle of the court to where the sword comes down, which is ahead of her.
const AHEAD := 2.7
## The height the sword hangs at, and how deep it goes in.
const ALOFT := 4.4
const DEPTH := 1.7
const FORMING := 0.34
## In degrees, so that it is broad from behind her as well as from the side.
const SWORD_TURN := -50.0
const CRUMBLING := 0.6
## Seconds for which everything stands after the blow.
const LINGERING := 0.75
const SLABS := 2.1
## The blow goes on in waves, each this share as strong as the one before. Slower ones would look
## as if time itself went slower.
const WAVES := 3
const BETWEEN_WAVES := 0.4
const WEAKER := 0.8

@export_group("Moments")
## Her sword meets the ground.
@export var plant := 0.55
## She leaves the ground.
@export var leap := 1.35
## The great sword begins to form.
@export var summon := 1.28
## It falls, and meets the ground as the blow lands.
@export var fall := 1.93

var _pillars := LightPillars.new()
var _sword := LightSword.new(GOLD, DEEP)
var _split := GroundSplit.new(GOLD, DEEP)
var _slabs := TornSlabs.new()
var _seal: ShowPiece


## The materials of everything in it.
static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([LightPillars.LIGHT, GroundSplit.CRACK])


func _set_up() -> void:
	var court := performance.ground
	var mark := court.translated_local(Vector3.FORWARD * AHEAD)
	mark.origin = Ground.under(performance.actor, mark.origin, 2.0, 4.0)
	_seal = ShowPiece.new(PlaneMesh.new(), SEAL).with(&"color", GOLD).with(&"emblem", EmblemGlyph.texture(performance.actor.combatant.emblem))
	for piece: Node3D in [_pillars, _sword, _split, _slabs, _seal]:
		add_child(piece)
	_pillars.put_up(court, performance.reach + 0.5, GOLD, DEEP)
	_sword.global_transform = mark.rotated_local(Vector3.UP, deg_to_rad(SWORD_TURN))
	_split.tear(mark, performance.reach + 0.5)
	_slabs.lay_out(mark, SLABS)
	_seal.global_transform = court.translated(Vector3.UP * 0.05).scaled_local(Vector3.ONE * performance.reach)
	_seal.visible = false
	_split.visible = false


func _show_moment(seconds: float, strength: float) -> void:
	var strike := performance.strike
	var gone := maxf(ShowPiece.share(seconds, strike + LINGERING, strike + LINGERING + CRUMBLING), 1.0 - strength)
	_pillars.show_moment(seconds - plant, _flash(seconds, strike), gone)
	_show_seal(seconds, strength)
	_show_sword(seconds, strike, gone)
	_split.visible = seconds >= strike and strength > 0.0
	_split.with(&"opened", ShowPiece.share(seconds, strike, strike + 0.16)).with(&"fading", ShowPiece.share(seconds, strike + LINGERING + 0.2, length))
	_slabs.show_moment(seconds - strike)
	_throw_effects(strike)


func _show_seal(seconds: float, strength: float) -> void:
	var opened := ShowPiece.share(seconds, plant, plant + 0.35)
	var fading := ShowPiece.share(seconds, performance.strike + LINGERING, performance.strike + LINGERING + 0.4)
	_seal.visible = opened > 0.0 and fading < 1.0
	_seal.with(&"opened", 1.0 - pow(1.0 - opened, 3.0)).with(&"pulse", _flash(seconds, plant))
	_seal.with(&"color", Color(GOLD, (1.0 - fading) * strength))


func _show_sword(seconds: float, strike: float, gone: float) -> void:
	var fallen := pow(ShowPiece.share(seconds, fall, strike), 2.2)
	_sword.visible = seconds >= summon and gone < 1.0
	_sword.with(&"formed", ShowPiece.share(seconds, summon, summon + FORMING)).with(&"gone", gone)
	_sword.with(&"flare", maxf(_flash(seconds, strike), 1.0 - ShowPiece.share(seconds, summon, fall)))
	_sword.global_position = _split_mouth() + Vector3.UP * lerpf(ALOFT, -DEPTH, fallen)


func _split_mouth() -> Vector3:
	return performance.ground * (Vector3.FORWARD * AHEAD)


func _throw_effects(strike: float) -> void:
	var feet := performance.ground.origin
	if _has_come(plant):
		effects.ring(feet, performance.reach, GOLD, 0.6, 0.3)
	if _has_come(leap):
		effects.ring(feet, 2.6, Color.WHITE, 0.4, 0.3)
	if _has_come(strike):
		effects.pillar(_split_mouth(), 1.7, GOLD, Color.WHITE, 1.5)
	for wave in WAVES:
		if _has_come(strike + wave * BETWEEN_WAVES):
			_send_wave(pow(WEAKER, wave))


func _send_wave(strength: float) -> void:
	effects.ring(_split_mouth(), performance.reach * 1.35 * strength, GOLD, 0.65, 0.22)
	effects.shards(_split_mouth() + Vector3.UP * 0.6, 6.5 * strength, GOLD, 0.6)


## Bright right after a moment, and over soon.
static func _flash(seconds: float, moment: float) -> float:
	return exp(-(seconds - moment) * 9.0) if seconds >= moment else 0.0
