class_name SwingTrail
extends Trail3D
## Fire that hangs in the air where the head of a weapon has just been. It follows the arc of the
## swing, also between two pictures, so that it stays round at a low frame rate.

const FIRE := preload("res://assets/shaders/effects/trail_fire.gdshader")
## How many seconds of the way it shows, how fast it gets that long, and how fast it catches up
## when the weapon stops.
const LASTING := 0.18
const GROWING := 18.0
const CATCHING_UP := 9.0
## Metres a second below which there is none.
const SLOWEST := 3.0
const WIDTH := 0.66
const SECTION := 0.12
const MOST_STEPS := 8
const NEARBY := 0.05

var _paint := ShaderMaterial.new()
var _weapon: Transform3D
var _going := Vector3.ZERO # metres a second, at the end of the last picture
var _swung := 0.0 # metres since it was last slow
var _begun := false


func _init() -> void:
	limit_mode = LIMIT_MODE_MAX_LENGTH
	max_length = 0.0
	mesh_alignment = MESH_ALIGNMENT_BILLBOARD
	min_section_length = SECTION
	tiling_mode = TILING_MODE_TILE
	pin_uv = true
	width_curve = _taper()
	color_gradient = _ages()
	material_mode = MATERIAL_MODE_CUSTOM
	_paint.shader = FIRE
	_paint.set_shader_parameter(&"noise", ShowPiece.NOISE)
	_paint.set_shader_parameter(&"tint", Color.WHITE)
	material = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Call every picture, with where the hand holds the [param weapon] and where its [param head] is
## from there. At a [param size] of 0 there is none, and [param hot] goes up to 1.
func follow(weapon: Transform3D, head: Vector3, delta: float, size: float, tint: Color, hot: float) -> void:
	if not _begun:
		_begun = true
		_weapon = weapon
		global_transform = Transform3D(weapon.basis.orthonormalized(), weapon * head)
		clear()
	if delta <= 0.0:
		return
	var moved := (weapon * head).distance_to(_weapon * head)
	var wanted := maxf(moved / delta - SLOWEST, 0.0) * LASTING
	_swung = _swung + moved if wanted > 0.0 else 0.0
	if wanted > max_length: # but never back into the wind-up, where it would fold over
		max_length = minf(lerpf(max_length, wanted, 1.0 - exp(-GROWING * delta)), maxf(_swung, max_length))
	else:
		max_length = lerpf(max_length, wanted, 1.0 - exp(-CATCHING_UP * delta))
	width = WIDTH * size
	visible = size > 0.02 and max_length > 0.02
	_paint.set_shader_parameter(&"tint", tint)
	_paint.set_shader_parameter(&"hot", hot)
	var steps := clampi(ceili(moved / SECTION), 1, MOST_STEPS)
	var bend := (_going * delta).limit_length(moved * 1.5) - _way(weapon, head, 0.0)
	for step in range(1, steps + 1):
		var share := float(step) / steps
		# It leaves the last place the way it came there, or the arc would have a corner in every picture.
		# It is held like the weapon, because a trail that goes along its own upright axis has no width.
		var held := _weapon.interpolate_with(weapon, share)
		global_transform = Transform3D(held.basis.orthonormalized(), held * head + bend * share * (1.0 - share) * (1.0 - share))
		force_update_transform() # which lets it take in this place before the next one
	_going = _way(weapon, head, 1.0 - NEARBY) / delta
	_weapon = weapon


## Which way the arc to where the weapon is now goes at a [param share] of it, and how far in all.
func _way(weapon: Transform3D, head: Vector3, share: float) -> Vector3:
	return (_weapon.interpolate_with(weapon, share + NEARBY) * head - _weapon.interpolate_with(weapon, share) * head) / NEARBY


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([FIRE])


## Wide behind the weapon, and pointed at its end.
static func _taper() -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.55), 0.0, 3.0)
	curve.add_point(Vector2(0.18, 1.0))
	curve.add_point(Vector2(1.0, 0.12), -1.4, 0.0)
	return curve


## The shader reads from the opacity how fresh the fire is: 1 at the weapon, 0 at the end.
static func _ages() -> Gradient:
	var ages := Gradient.new()
	ages.set_color(0, Color.WHITE)
	ages.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	return ages
