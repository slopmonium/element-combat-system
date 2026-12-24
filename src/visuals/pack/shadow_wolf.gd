class_name ShadowWolf
extends MeshInstance3D
## The looks of a wolf made of shadow. It is told where it is, and its legs follow from how it
## gets there: they stand, walk, bound, and stretch in a leap.

const WOLF := preload("res://assets/shaders/effects/shadow_wolf.gdshader")
const NOISE: Texture2D = preload("res://assets/textures/noise.png")
## Metres that one round of its legs covers, at a walk and at a full run.
const STRIDE := 1.25
const BOUND := 2.9
## Metres a second at which it walks, begins to run, and runs with all its might.
const WALKING := 0.9
const TROTTING := 3.0
const RUNNING := 7.0
## How far smoke is drawn out that is about to be a wolf.
const DRAWN_OUT := 0.9
## How steeply it may look up or down, as a share.
const STEEPEST := 0.75
## How quickly its legs fall into another gait.
const SHIFTING := 9.0

var _paint := ShaderMaterial.new()
var _size: float
var _rounds: float
var _haste := 0.0
var _stir := 0.0


## [param size] is how high its head is, in metres, and [param late] by which share of a round its
## legs differ from those of the others.
func _init(size: float, late: float) -> void:
	mesh = WolfShape.mesh()
	_paint.shader = WOLF
	_paint.set_shader_parameter(&"noise", NOISE)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	extra_cull_margin = 1.0 # its shader reaches out of its shape
	visible = false
	_size = size
	_rounds = late


## Builds the shape too, so that it is there when the first one is needed.
static func materials() -> Array[Material]:
	WolfShape.mesh()
	return EffectSamples.of_shaders([WOLF])


## On its feet, running at [param speed] metres a second.
func run(at: Vector3, way: Vector3, speed: float, delta: float) -> void:
	_haste = lerpf(_haste, smoothstep(TROTTING, RUNNING, speed), minf(delta * SHIFTING, 1.0))
	_stir = lerpf(_stir, smoothstep(0.0, WALKING, speed), minf(delta * SHIFTING, 1.0))
	_rounds += speed * delta / (lerpf(STRIDE, BOUND, _haste) * _size)
	# Its body rocks as it bounds: up as the hind legs push, down as it lands.
	_stand(at, way, 0.16 * cos(_rounds * TAU) * _haste)


## In the air. It pushes off, stretches, and gathers its legs again by the end.
func fly(at: Vector3, way: Vector3, share: float, delta: float) -> void:
	_haste = lerpf(_haste, 1.0, minf(delta * SHIFTING * 2.0, 1.0))
	_stir = _haste
	var wanted := 0.62 + share * 0.76
	_rounds += wrapf(wanted - _rounds, -0.5, 0.5) * minf(delta * 24.0, 1.0)
	_stand(at, way, 0.0)


## [param formed] goes from 0, smoke, to 1, a wolf.
func form(formed: float) -> void:
	visible = formed > 0.0
	_paint.set_shader_parameter(&"formed", formed)
	_paint.set_shader_parameter(&"drawn_out", DRAWN_OUT * (1.0 - formed))


func _stand(at: Vector3, way: Vector3, rocking: float) -> void:
	var flat := Vector3(way.x, 0, way.z).normalized()
	var ahead := (flat + Vector3.UP * clampf(way.normalized().y, -STEEPEST, STEEPEST)).normalized() if not flat.is_zero_approx() else -global_basis.z.normalized()
	global_transform = Transform3D((Basis.looking_at(ahead) * Basis(Vector3.RIGHT, rocking)).scaled_local(Vector3.ONE * _size), at)
	_paint.set_shader_parameter(&"rounds", _rounds)
	_paint.set_shader_parameter(&"haste", _haste)
	_paint.set_shader_parameter(&"stir", _stir)
