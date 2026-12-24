class_name ShadowWolf
extends ShowPiece
## A wolf made of shadow. It is told where it runs, and its legs follow from that.

const WOLF := preload("res://assets/shaders/effects/shadow_wolf.gdshader")
## Metres that a wolf covers with one bound.
const BOUND := 2.7
## How far smoke is drawn out that is about to be a wolf.
const DRAWN_OUT := 1.1
## How steeply it may look up or down, as a share.
const STEEPEST := 0.75

var _size: float
var _ran := 0.0
var _was_at := Vector3.INF


## [param size] is how high its head is, in metres, and [param late] by which share of a bound its legs differ from
## those of the others.
func _init(size: float, late: float) -> void:
	super(WolfShape.mesh(), WOLF)
	extra_cull_margin = 1.0 # its shader reaches out of its shape
	_size = size
	_ran = late
	visible = false


## Builds the shape too, so that it is there when the first one is needed.
static func materials() -> Array[Material]:
	WolfShape.mesh()
	return EffectSamples.of_shaders([WOLF])


## [param formed] goes from 0, smoke, to 1, a wolf.
func run(to: Vector3, way: Vector3, formed: float) -> void:
	visible = formed > 0.0 and not way.is_zero_approx()
	if not visible:
		_was_at = Vector3.INF
		return
	if _was_at.is_finite():
		_ran += to.distance_to(_was_at) / (BOUND * _size)
	_was_at = to
	var flat := Vector3(way.x, 0, way.z).normalized()
	var ahead := (flat + Vector3.UP * clampf(way.normalized().y, -STEEPEST, STEEPEST)).normalized() if not flat.is_zero_approx() else way
	# Its body rocks as it bounds: up as the hind legs push, down as it lands.
	var rocking := Basis(Vector3.RIGHT, 0.16 * cos(_ran * TAU))
	global_transform = Transform3D((Basis.looking_at(ahead) * rocking).scaled_local(Vector3.ONE * _size), to)
	with(&"bounds", _ran).with(&"formed", formed).with(&"drawn_out", DRAWN_OUT * (1.0 - formed))
