class_name NoFixedAddressShow
extends BurstShow
## Wren's ultimate is a ride on a storm. He crouches low while the wind gathers around him, and
## leaps with all his strength. His cape opens like wings, and he rides the whirlwind up until he
## is a small shape in front of the sun. He falls out of it head first, and where his spear strikes
## the storm bursts apart over the ground and sweeps the clouds away.

const GLARE := preload("res://assets/shaders/effects/sun_glare.gdshader")
const AIR := Color("9fd0ff")
const SWIFT := Color("72a9f2")
## How far behind him the sun seems to be, as the camera sees it, and how large it is there.
const BEHIND := 16.0
const SUN_SIZE := 34.0
## How strongly the air is pushed about by the storm and by the spear.
const GALE := 0.5
const SLAM := 1.6
## How far the air spreads over the ground when he leaps, in metres.
const LEAP_RING := 3.4
## Seconds between two pushes while it turns.
const BETWEEN_GUSTS := 0.22
## Seconds until the clouds are gone.
const CLOUDS_SWEPT := 0.7

@export_group("Moments")
## The wind begins to turn around him while he crouches.
@export var gather := 0.15
## His cape catches the wind.
@export var catches := 0.58
## He leaps.
@export var lift := 0.77
## He is up there, in front of the sun, and it is behind him until he falls.
@export var hang := 1.55
## He tips over and folds his wings.
@export var tip := 2.03
## He gets up again and shrugs.
@export var shrug := 3.05

var _storm := Whirlwind.new(AIR)
var _sky := SkySweep.new()
var _glare: ShowPiece
var _gusts := 0


## The materials of everything it shows.
static func materials() -> Array[Material]:
	return Whirlwind.materials() + EffectSamples.of_shaders([GLARE])


func _set_up() -> void:
	add_child(_storm)
	_storm.global_position = performance.centre
	var pane := QuadMesh.new()
	pane.size = Vector2.ONE
	_glare = ShowPiece.new(pane, GLARE)
	_glare.sorting_offset = -20.0 # behind the storm
	add_child(_glare)


func _exit_tree() -> void:
	_sky.clear()
	_ask_figure(0.0, 0.0, FaceShapes.CALM)


func _show_moment(seconds: float, strength: float) -> void:
	var strike := performance.strike
	var opened := smoothstep(0.0, 1.0, ShowPiece.share(seconds, catches, catches + 0.35)) * (1.0 - smoothstep(0.0, 1.0, ShowPiece.share(seconds, tip, tip + 0.14)))
	var freed := smoothstep(0.0, 1.0, ShowPiece.share(seconds, catches, catches + 0.3)) * (1.0 - smoothstep(0.0, 1.0, ShowPiece.share(seconds, strike, strike + 0.35)))
	_ask_figure(opened * strength, freed * strength, _face_at(seconds) if strength >= 1.0 else FaceShapes.CALM)
	_turn_storm(seconds, strength)
	_place_sun(seconds, strength)
	_push_air(seconds)
	_sky.show_moment(ShowPiece.share(seconds, strike, strike + CLOUDS_SWEPT), strength * ShowPiece.share(seconds, strike, strike + 0.08))
	if _has_come(lift):
		effects.ring(performance.centre, LEAP_RING, AIR, 0.45, 0.16)
		Wind.blast(performance.centre, SLAM)
	if _has_come(strike):
		effects.star(performance.centre + Vector3.UP * 0.5, 2.0, AIR, 0.18)
		effects.ring(performance.centre, performance.reach * 1.15, AIR, 0.6, 0.22)
		effects.ring(performance.centre, performance.reach * 0.7, SWIFT, 0.75, 0.12)


func _turn_storm(seconds: float, strength: float) -> void:
	var rising := 0.22 * smoothstep(0.0, 1.0, ShowPiece.share(seconds, gather, lift)) + 0.78 * smoothstep(0.0, 1.0, ShowPiece.share(seconds, lift - 0.1, hang + 0.1))
	var burst := 1.0 - pow(1.0 - ShowPiece.share(seconds, performance.strike, performance.strike + 0.75), 2.6)
	_storm.leave_visible(performance.joint(&"torso").origin)
	var begun := strength * ShowPiece.share(seconds, gather, gather + 0.2)
	var air := begun * (1.0 - ShowPiece.share(seconds, performance.strike + 0.35, performance.strike + 0.85))
	_storm.show_moment(maxf(seconds - gather, 0.0), rising, burst, air, begun * (1.0 - ShowPiece.share(seconds, performance.strike + 0.5, length)))


## Behind him, whoever looks up at him from where.
func _place_sun(seconds: float, strength: float) -> void:
	var shining := smoothstep(0.0, 1.0, ShowPiece.share(seconds, hang - 0.25, hang + 0.05)) * (1.0 - smoothstep(0.0, 1.0, ShowPiece.share(seconds, tip + 0.2, performance.strike)))
	var camera := get_viewport().get_camera_3d()
	_glare.visible = shining > 0.0 and strength > 0.0 and camera != null
	if not _glare.visible:
		return
	var chest := performance.joint(&"torso").origin
	if seconds < tip:
		var away := (chest - camera.global_position).normalized()
		_glare.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * SUN_SIZE), chest + away * BEHIND)
	_glare.with(&"strength", shining * strength).with(&"flow", seconds)


## So that grass, banners and the clothes of others feel it.
func _push_air(seconds: float) -> void:
	if _has_come(performance.strike):
		Wind.blast(performance.centre, SLAM)
	elif seconds >= gather + _gusts * BETWEEN_GUSTS and seconds < performance.strike:
		_gusts += 1
		Wind.blast(performance.centre, GALE)


func _face_at(seconds: float) -> StringName:
	if seconds >= catches and seconds < tip or seconds >= shrug:
		return FaceShapes.GRIN if seconds < shrug else FaceShapes.SMILE
	return FaceShapes.DETERMINED


func _ask_figure(opened: float, freed: float, expression: StringName) -> void:
	var visual := ActorVisual.of(performance.actor) if performance and is_instance_valid(performance.actor) else null
	if visual:
		visual.ride_wind(opened, freed)
		visual.pull_face(expression)
