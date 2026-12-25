class_name CrownView
extends Node3D
## Shows a crown where it is: on a head, in a hand, on the ground, or floating over somebody who took it.

## Where it sits, seen from the joint of a head.
const SEAT := Vector3(0, 0.232, 0.01)
## Seconds that it takes from one place to the next.
const PASSING := 0.16
## On the ground and over a head it is a little larger than on one, or it would hardly be seen.
const LOOSE_SIZE := 1.6
const FLOATING_SIZE := 1.25
## How far its lower edge is under its middle, and how it leans once it lies still.
const EDGE := 0.03
const LEAN := 0.32
const ROUNDS := 2.5
const OVER_HEAD := 0.34
const TURNING := 1.4
const BOBBING := 0.05
## In these last seconds it shakes, because it is about to leave.
const UNREST := 2.5
const SHAKING := 0.16

var _crown: Crown
var _look: CrownLook
var _light: CrownLight
var _before: Transform3D
var _passed := 1.0
var _turned := 0.0


func _init(crown: Crown, emblem: Emblem.Id) -> void:
	_crown = crown
	_look = CrownLook.new(EmblemCatalog.color_of(emblem))
	_light = CrownLight.new(emblem, crown.definition.reach)
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_look)
	add_child(_light)
	crown.moved.connect(_on_moved)


func _process(delta: float) -> void:
	_turned += delta * TURNING
	_passed = minf(_passed + delta / PASSING, 1.0)
	var wanted := _wanted()
	_look.global_transform = wanted if _passed >= 1.0 else _before.interpolate_with(wanted, smoothstep(0.0, 1.0, _passed))


func _on_moved(to: Crown.Spot) -> void:
	_before = _look.global_transform
	_passed = 0.0
	if to == Crown.Spot.LYING:
		_light.shine_at(_crown.goal)
	else:
		_light.go_out()


func _wanted() -> Transform3D:
	match _crown.place:
		Crown.Spot.WORN:
			return _on_joint(&"head", SEAT)
		Crown.Spot.CARRIED:
			var claim := Heirs.claim_of(_crown.bearer.body as Actor)
			return _upright(claim) if claim.held_upright else _on_joint(claim.held_by, claim.held_at)
		Crown.Spot.STOLEN:
			return _floating()
		Crown.Spot.ROLLING:
			return _rolling()
	return _lying(_crown.goal)


func _on_joint(title: StringName, at: Vector3) -> Transform3D:
	return ActorVisual.of(_crown.bearer.body).joint(title) * Transform3D(Basis(), at)


func _upright(claim: ClaimDefinition) -> Transform3D:
	var hand := ActorVisual.of(_crown.bearer.body).joint(claim.held_by)
	var facing := (_crown.bearer.body as Node3D).global_basis.orthonormalized().scaled(hand.basis.get_scale())
	return Transform3D(facing, hand.origin + facing * claim.held_at)


func _floating() -> Transform3D:
	var bearer := _crown.bearer
	var height := bearer.stature() + OVER_HEAD + sin(_turned * 2.0) * BOBBING
	var unrest := smoothstep(UNREST, 0.0, _crown.definition.stolen.duration - _crown.since)
	var basis := Basis(Vector3.UP, _turned) * Basis(Vector3.RIGHT, sin(_crown.since * 38.0) * SHAKING * unrest)
	return Transform3D(basis.scaled(Vector3.ONE * FLOATING_SIZE), (bearer.body as Node3D).get_global_transform_interpolated().origin + Vector3.UP * height)


## It turns over and over, and comes to rest the right way up.
func _rolling() -> Transform3D:
	var share := minf(_crown.since / _crown.definition.rolling, 1.0)
	var at := _crown.get_global_transform_interpolated().origin
	var way := (_crown.goal - at) * Vector3(1, 0, 1)
	if way.length() < 0.05:
		return _lying(at)
	var over := Vector3.UP.cross(way.normalized())
	var basis := Basis(over, TAU * ROUNDS * (1.0 - pow(1.0 - share, 2.0))) * Basis(Vector3.RIGHT, LEAN)
	return Transform3D(basis.scaled(Vector3.ONE * LOOSE_SIZE), at + Vector3.UP * (EDGE + CrownLook.BAND * absf(sin(share * PI))) * LOOSE_SIZE)


func _lying(at: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, LEAN).scaled(Vector3.ONE * LOOSE_SIZE), at + Vector3.UP * (EDGE + sin(LEAN) * CrownLook.BAND) * LOOSE_SIZE)
