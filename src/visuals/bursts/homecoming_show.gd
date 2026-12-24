class_name HomecomingShow
extends BurstShow
## Oma's ultimate calls everyone home: night falls until nothing shines but her lantern. She
## breathes life into its flame, and as her shield strikes the ground its light rolls out over
## the court, wave after wave, and leaves the day behind.

const HEARTH := Color("ffb04a")
## Where the flame is, seen from the hand that holds the lantern.
const FLAME := Vector3(0.0, 0.43, 0.0)
## Metres that light reaches: when the lantern burns as always, and after she has blown on it.
const CALM_GLOW := 0.7
const FULL_GLOW := 3.4
## How strongly the flame shines then.
const FULL_HEAT := 3.2
## Metres that the light rolls in a second.
const ROLLING := 26.0

@export_group("Moments")
## Night begins to fall, and how long it takes.
@export var dusk := 0.05
@export var falling := 0.55
## She closes her eyes to draw breath.
@export var breath := 0.40
## The breath reaches the flame.
@export var flare := 0.80
## She opens her eyes and smiles at it.
@export var smile := 1.12
## She looks up to where the shield will land.
@export var resolve := 1.42
## The last of the night is gone.
@export var daybreak := 2.95

var _night := Nightfall.new()
var _swell := LightSwell.new(HEARTH)
var _flame := FurnaceFlame.new()
var _shown_at := 0.0


## The materials of everything in the world. That of the night is laid over the picture.
static func materials() -> Array[Material]:
	return LightSwell.materials() + FurnaceFlame.materials()


func _set_up() -> void:
	add_child(_night)
	var mask := FigureMask.new(ActorVisual.of(performance.actor))
	add_child(mask)
	_night.keep(mask)
	add_child(_swell)
	add_child(_flame)


func _exit_tree() -> void:
	_ask_figure(1.0, FaceShapes.CALM)


func _show_moment(seconds: float, strength: float) -> void:
	var strike := performance.strike
	var life := _life_at(seconds)
	var lantern := performance.joint(&"item_r") * FLAME
	_ask_figure(lerpf(1.0, FULL_HEAT, life * strength), _face_at(seconds) if strength >= 1.0 else FaceShapes.CALM)
	_night.light(lantern, lerpf(CALM_GLOW, FULL_GLOW, life), performance.ground.origin.y)
	var night := smoothstep(0.0, 1.0, ShowPiece.share(seconds, dusk, dusk + falling)) * (1.0 - smoothstep(0.0, 1.0, ShowPiece.share(seconds, strike + 0.45, daybreak)))
	_night.show_moment(night * strength, performance.centre, maxf(seconds - strike, 0.0) * ROLLING)
	_swell.show_moment(performance.centre, performance.reach, seconds - strike if strength > 0.0 else -1.0)
	_flame.follow(lantern, seconds - _shown_at, _leap_at(seconds) * strength, HEARTH)
	_shown_at = seconds
	_throw_effects()


## How much the flame has been fanned, from 0 to 1. It leaps up, sinks a little, and flares
## once more when the shield lands.
func _life_at(seconds: float) -> float:
	var fanned := 0.72 * smoothstep(0.0, 1.0, ShowPiece.share(seconds, flare, flare + 0.30))
	var leaping := 0.28 * sin(PI * ShowPiece.share(seconds, flare, flare + 0.45))
	var flicker := 0.05 * sin(seconds * 23.0) * fanned
	var struck := 0.28 * ShowPiece.share(seconds, performance.strike - 0.02, performance.strike + 0.05)
	return clampf(fanned + leaping + flicker + struck, 0.0, 1.0) * (1.0 - ShowPiece.share(seconds, performance.strike + 0.6, length))


## Fire licks out of the glass where the breath meets it, and where the shield lands.
func _leap_at(seconds: float) -> float:
	var fanned := ShowPiece.share(seconds, flare, flare + 0.10) * (1.0 - 0.72 * smoothstep(0.0, 1.0, ShowPiece.share(seconds, flare + 0.15, flare + 0.55)))
	return 0.72 * fanned * (1.0 - ShowPiece.share(seconds, performance.strike + 0.5, performance.strike + 0.9))


func _face_at(seconds: float) -> StringName:
	if seconds >= breath and seconds < smile:
		return FaceShapes.BREATH
	if seconds >= smile and seconds < resolve or seconds >= daybreak:
		return FaceShapes.SMILE
	return FaceShapes.CALM if seconds < breath else FaceShapes.DETERMINED


func _ask_figure(heat: float, expression: StringName) -> void:
	var visual := ActorVisual.of(performance.actor) if performance and is_instance_valid(performance.actor) else null
	if visual:
		visual.burn(heat)
		visual.pull_face(expression)


func _throw_effects() -> void:
	if _has_come(performance.strike):
		effects.star(performance.centre + Vector3.UP * 0.4, 2.6, HEARTH, 0.24)
