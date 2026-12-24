class_name FeedingTimeShow
extends BurstShow
## Rusk's ultimate lets the pack out. She howls, and the light sinks to a blood-red dusk. Shadow
## wolves leap out of her pelt and hunt with her, wave after wave, and after the last blow they
## melt back into it and take the dusk with them.

const BLOOD := Color("ff2a24")
## Where the pelt is, seen from her chest.
const PELT := Vector3(0, 0.10, 0.22)
## Metres that the dusk rolls in a second, and how far it goes.
const ROLLING := 38.0
const WIDEST := 21.0

@export_group("Moments")
## She throws her head back, and the dusk begins to roll.
@export var howl := 0.62
## The first wolves are out, and she runs.
@export var hunt := 1.25
## The day comes back, and how long that takes.
@export var daybreak := 3.1
@export var clearing := 0.55

var _dusk := BloodDusk.new()
var _pack := ShadowPack.new()


## The materials of everything in the world. That of the dusk is laid over the picture.
static func materials() -> Array[Material]:
	return ShadowWolf.materials()


func _set_up() -> void:
	add_child(_dusk)
	var mask := FigureMask.new(ActorVisual.of(performance.actor))
	add_child(mask)
	_dusk.keep(mask)
	_dusk.stand_on(performance.ground.origin.y)
	add_child(_pack)
	var bites: PackedFloat32Array = []
	for blow in performance.blows():
		bites.append(blow.time)
	_pack.lay_out(performance.ground, performance.centre, performance.ground * Vector3(0, 0.6, 3.0), bites)


func _exit_tree() -> void:
	_pull_face(FaceShapes.CALM)


func _show_moment(seconds: float, strength: float) -> void:
	_pull_face(_face_at(seconds) if strength >= 1.0 else FaceShapes.CALM)
	var pelt := performance.joint(&"torso") * PELT
	_pack.show_moment(seconds, pelt, strength)
	var spread := minf(maxf(seconds - howl, 0.0) * ROLLING, WIDEST)
	var drawn_in := smoothstep(0.0, 1.0, ShowPiece.share(seconds, daybreak, daybreak + clearing))
	_dusk.show_moment(pelt, lerpf(spread, 0.0, drawn_in), strength, _shock_at(seconds))
	_throw_effects()


func _face_at(seconds: float) -> StringName:
	if seconds < howl - 0.1:
		return FaceShapes.DETERMINED
	return FaceShapes.BREATH if seconds < hunt - 0.15 else FaceShapes.GRIN


## Every blow flashes for an instant, the last one the most.
func _shock_at(seconds: float) -> float:
	var shock := 0.0
	for blow in performance.blows():
		if seconds >= blow.time:
			shock = maxf(shock, exp(-(seconds - blow.time) * 13.0) * (1.0 if blow.time == performance.strike else 0.45))
	return shock


func _pull_face(expression: StringName) -> void:
	var visual := ActorVisual.of(performance.actor) if performance and is_instance_valid(performance.actor) else null
	if visual:
		visual.pull_face(expression)


func _throw_effects() -> void:
	var middle := performance.centre + Vector3.UP * 0.9
	if _has_come(performance.strike):
		effects.star(middle, 1.1, BLOOD, 0.14)
		effects.ring(performance.centre, performance.reach, BLOOD, 0.55, 0.2)
