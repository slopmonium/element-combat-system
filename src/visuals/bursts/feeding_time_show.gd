class_name FeedingTimeShow
extends BurstShow
## Rusk's ultimate lets the pack out. She howls, and the light sinks to a blood-red dusk while the
## wolves pour out of her pelt. They are the ones that hunt later, so they are not part of the
## show. As she points them at the prey, the day comes back.

const BLOOD := Color("ff2a24")
## Where the pelt is, seen from her chest.
const PELT := Vector3(0, 0.10, 0.22)
## Metres that the dusk rolls in a second, and how far it goes.
const ROLLING := 38.0
const WIDEST := 21.0

@export_group("Moments")
## She throws her head back, and the dusk begins to roll.
@export var howl := 0.62
## The pack is out, and she grins.
@export var joy := 1.2
## She lets them loose. The day comes back, and how long that takes.
@export var daybreak := 1.87
@export var clearing := 0.5

var _dusk := BloodDusk.new()


func _set_up() -> void:
	add_child(_dusk)
	var mask := FigureMask.new(ActorVisual.of(performance.actor))
	add_child(mask)
	_dusk.keep(mask)
	_dusk.stand_on(performance.ground.origin.y)


## The howl is only the beginning.
func _has_happened() -> bool:
	return performance.seconds >= daybreak


func _exit_tree() -> void:
	_pull_face(FaceShapes.CALM)


func _show_moment(seconds: float, strength: float) -> void:
	_pull_face(_face_at(seconds) if strength >= 1.0 else FaceShapes.CALM)
	var spread := minf(maxf(seconds - howl, 0.0) * ROLLING, WIDEST)
	var drawn_in := smoothstep(0.0, 1.0, ShowPiece.share(seconds, daybreak, daybreak + clearing))
	_dusk.show_moment(performance.joint(&"torso") * PELT, lerpf(spread, 0.0, drawn_in), strength, _shock_at(seconds))
	if _has_come(performance.strike):
		effects.ring(performance.centre, performance.reach, BLOOD, 0.6, 0.2)


func _face_at(seconds: float) -> StringName:
	if seconds < howl - 0.1:
		return FaceShapes.DETERMINED
	return FaceShapes.BREATH if seconds < joy else FaceShapes.GRIN


## The howl presses the picture together for an instant.
func _shock_at(seconds: float) -> float:
	return exp(-(seconds - performance.strike) * 9.0) if seconds >= performance.strike else 0.0


func _pull_face(expression: StringName) -> void:
	var visual := ActorVisual.of(performance.actor) if performance and is_instance_valid(performance.actor) else null
	if visual:
		visual.pull_face(expression)
