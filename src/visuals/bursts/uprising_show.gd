class_name UprisingShow
extends BurstShow
## Ember's ultimate is a forge: she kicks the furnace in her hammer awake and strikes the ground
## like an anvil. With every blow the hammer glows hotter and the cracks run further, until fire
## bursts out of them. Then they cool.

const EMBER := Color("ff6a1c")
const FLAME := Color("ff8e1f")
const BLAZE := Color("ffb02e")
const MAGMA := Color("f03408")
const DEEP := Color("5c1204")
const SMOKE := Color("6d5a58")
## From her hand to the middle of the hammer's head.
const HAMMER_HEAD := Vector3(0, 0.80, 0)
const TEARING := 0.22
## How far down the melt stands in the cracks after each blow, in metres. It rises, and sinks as it cools.
const DEPTHS: Array[float] = [0.42, 0.30, 0.10]
const SUNK := 0.5
const SURGING := 0.18
const SLABS := 2.2
## Seconds for which the cracks stay hot after the last blow.
const GLOWING := 0.8
## The fire bursts out of the cracks so many metres from the middle, one ring after the other.
const ERUPTIONS: Array[float] = [1.8, 3.6, 5.4]
const BETWEEN_ERUPTIONS := 0.2
## None within an angle around where the camera stands by then, which is behind her on the right.
const SPARED := 2.7
const SPARED_MIDDLE := 0.8
const WAVES := 3
const BETWEEN_WAVES := 0.4
const WEAKER := 0.8

@export_group("Moments")
## Her boot meets the furnace.
@export var kick := 0.6
## The furnace falls shut.
@export var shut := 4.08
## She grins at her foes, and minds her work again.
@export var grin := 1.02
@export var sober := 3.6

@export_group("Heat")
## How hot the hammer is after the kick, after each blow, and before the last one.
@export var heats: PackedFloat32Array = [2.2, 2.8, 3.8]
@export var white_hot := 6.0

var _blows: Array[StrikeCue] = []
var _cracks: Array[GroundSplit] = []
var _slabs := TornSlabs.new()
var _flame := FurnaceFlame.new()
var _trail := SwingTrail.new()
var _fire := FireTongues.new()
var _anvil: Transform3D
var _shown_at := 0.0


## The materials of everything in it.
static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([GroundSplit.CRACK]) + FurnaceFlame.materials() + SwingTrail.materials()


func _set_up() -> void:
	_anvil = Transform3D(performance.ground.basis, performance.centre)
	_blows = performance.blows()
	for blow in _blows.size():
		var split := GroundSplit.new([MAGMA, EMBER, FLAME][mini(blow, 2)], DEEP).chasm(DEPTHS[0])
		_cracks.append(split)
		add_child(split)
		split.shatter(_anvil, 5 + blow * 2, _blows[blow].hit.reach, 0.38 + blow * 0.04)
		split.visible = false
	add_child(_slabs)
	_slabs.lay_out(_anvil, SLABS)
	add_child(_flame)
	add_child(_trail)
	add_child(_fire)
	_lay_fire()


func _exit_tree() -> void:
	_heat_up(1.0, &"")


func _show_moment(seconds: float, strength: float) -> void:
	var heat := lerpf(1.0, _heat_at(seconds), strength)
	_heat_up(heat, FaceShapes.GRIN if seconds >= grin and seconds < sober and strength >= 1.0 else &"")
	_show_flame(seconds, heat, strength)
	for blow in _blows.size():
		_show_cracks(blow, seconds, strength)
	_slabs.show_moment(seconds - performance.strike)
	_fire.show_moment(seconds - performance.strike if strength > 0.0 else -1.0)
	_throw_effects()


## It leaps up with the kick and with every blow, sinks a little in between, and dies when the furnace shuts.
func _heat_at(seconds: float) -> float:
	if seconds < kick:
		return lerpf(1.0, 0.5, ShowPiece.share(seconds, 0.0, kick)) # nearly out
	var stage := 0
	var since := kick
	for blow in _blows.size() - 1:
		if seconds >= _blows[blow].time:
			stage = blow + 1
			since = _blows[blow].time
	var heat := heats[stage] * (1.0 + 0.8 * _flash(seconds, since))
	if stage == _blows.size() - 1:
		heat = lerpf(heat, white_hot, ShowPiece.share(seconds, since + 0.2, performance.strike - 0.1))
	return lerpf(heat, 1.0, ShowPiece.share(seconds, performance.strike, shut))


func _heat_up(heat: float, expression: StringName) -> void:
	var visual := ActorVisual.of(performance.actor) if performance and is_instance_valid(performance.actor) else null
	if visual:
		visual.burn(heat)
		visual.pull_face(expression)


## When the furnace is shut, all that comes out of it is a puff of smoke.
func _show_flame(seconds: float, heat: float, strength: float) -> void:
	var delta := seconds - _shown_at
	_shown_at = seconds
	var smoking := ShowPiece.share(seconds, shut - 0.12, shut + 0.05)
	var size := (0.35 + heat * 0.17) * ShowPiece.share(seconds, kick, kick + 0.08)
	size = lerpf(size, 1.3 * (1.0 - ShowPiece.share(seconds, shut, length - 0.1)), smoking)
	var hotness := clampf((heat - 1.0) / (white_hot - 1.0), 0.0, 1.0)
	var color := MAGMA.lerp(BLAZE, hotness).lerp(SMOKE, smoking)
	color.a = lerpf(1.0, 0.75, smoking) * strength
	var hammer := performance.joint(&"item_r")
	_flame.follow(hammer * HAMMER_HEAD, delta, size, color)
	_trail.follow(hammer, HAMMER_HEAD, delta, size * lerpf(0.95, 1.15, hotness) * (1.0 - smoking), color, hotness)


func _show_cracks(blow: int, seconds: float, strength: float) -> void:
	var since: float = _blows[blow].time
	var cooled := ShowPiece.share(seconds, performance.strike + GLOWING, length)
	_cracks[blow].visible = seconds >= since and cooled < 1.0 and strength > 0.0
	_cracks[blow].with(&"opened", ShowPiece.share(seconds, since, since + TEARING)).with(&"fading", maxf(cooled, 1.0 - strength)).chasm(_melt_at(seconds))


func _throw_effects() -> void:
	var middle := _anvil.origin
	if _has_come(kick):
		var furnace := performance.joint(&"item_r") * HAMMER_HEAD
		effects.star(furnace, 0.9, FLAME, 0.2)
		effects.shards(furnace, 1.6, EMBER, 0.4)
	for blow in _blows.size():
		if _has_come(_blows[blow].time):
			effects.star(middle + Vector3.UP * 0.3, 1.8 + blow * 0.4, FLAME, 0.22)
			effects.shards(middle + Vector3.UP * 0.3, 4.2 + blow * 0.8, FLAME, 0.5 + blow * 0.06)
	for wave in range(1, WAVES):
		if _has_come(performance.strike + wave * BETWEEN_WAVES):
			effects.ring(middle, performance.reach * pow(WEAKER, wave), EMBER, 0.6, 0.2)
			effects.shards(middle + Vector3.UP * 0.5, 5.0 * pow(WEAKER, wave), FLAME, 0.55)


## The fire comes from the cracks of the last blow, but not where it would hide everything.
func _lay_fire() -> void:
	var clear := _anvil.basis * Vector3(sin(SPARED_MIDDLE), 0.0, cos(SPARED_MIDDLE))
	for ring in ERUPTIONS.size():
		var spots: PackedVector3Array = []
		for spot in _cracks[-1].spots_along(ERUPTIONS[ring]):
			if (spot - _anvil.origin).angle_to(clear) > SPARED / 2.0:
				spots.append(spot)
		_fire.place(spots, ring * BETWEEN_ERUPTIONS, 0.8 + ring * 0.15, [FLAME, EMBER, MAGMA][ring])


## How far below the ground the melt stands.
func _melt_at(seconds: float) -> float:
	var depth := DEPTHS[0]
	for blow in range(1, _blows.size()):
		depth = lerpf(depth, DEPTHS[mini(blow, 2)], smoothstep(0.0, SURGING, seconds - _blows[blow].time))
	return lerpf(depth, SUNK, ShowPiece.share(seconds, performance.strike + 0.35, length))


## Bright right after a moment, and over soon.
static func _flash(seconds: float, moment: float) -> float:
	return exp(-(seconds - moment) * 7.0) if seconds >= moment else 0.0
