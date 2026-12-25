class_name ThreadLook
extends Node3D
## A thread twisted from three colours, between two people. It is spun from both ends toward the
## middle, and when it is cut both halves fly back.

const RADIUS := 0.045
const SAG := 0.32
const STEPS := 14
const SIDES := 5
const TWISTS := 26.0
## Where it is held, as a share of the height of whoever holds it.
const HEART := 0.66
const SPINNING := 0.45
const TEARING := 0.22
## How much thicker it is for a moment when it keeps a blow off.
const SWELLING := 2.4
const FADING := 5.0
const PALE := Color("fff1dc")

static var _halves: Dictionary[Color, ArrayMesh] = {}

var _from: Actor
var _to: Actor
var _ends: Array[MeshInstance3D] = []
var _long := 0.0
var _swelling := 0.0
var _tween: Tween


func _init(from: Actor, to: Actor, color: Color) -> void:
	_from = from
	_to = to
	top_level = true
	for end in 2:
		var half := MeshInstance3D.new()
		half.mesh = _half(color)
		half.material_override = Stonework.shine()
		half.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(half)
		_ends.append(half)


func spin() -> void:
	show()
	_run(1.0, SPINNING, Tween.EASE_OUT)


func tear() -> void:
	_run(0.0, TEARING, Tween.EASE_IN)
	_tween.tween_callback(hide)


func light_up() -> void:
	_swelling = 1.0


func _process(delta: float) -> void:
	if not is_instance_valid(_from) or not is_instance_valid(_to):
		hide()
		return
	_swelling = move_toward(_swelling, 0.0, delta * FADING)
	var ends: Array[Vector3] = [_heart(_from), _heart(_to)]
	for end in 2:
		var way := ends[1 - end] - ends[end]
		if way.length() < 0.1 or _long <= 0.001:
			_ends[end].hide()
			continue
		_ends[end].show()
		var thick := lerpf(1.0, SWELLING, _swelling)
		_ends[end].global_transform = Transform3D(Basis.looking_at(way).scaled_local(Vector3(thick, lerpf(1.0, 1.25, _swelling), way.length() * _long)), ends[end])


func _run(long: float, seconds: float, ease_kind: Tween.EaseType) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(ease_kind)
	_tween.tween_property(self, "_long", long, seconds)


static func _heart(actor: Actor) -> Vector3:
	return actor.global_position + Vector3.UP * actor.definition.height * HEART


## From one end to the middle, along -Z, for a thread one metre long.
static func _half(color: Color) -> ArrayMesh:
	if not _halves.has(color):
		var tones: Array[Color] = [color.darkened(0.1), color.lerp(PALE, 0.35), color.darkened(0.4)]
		var part := PartMesh.new()
		for strand in tones.size():
			var path: PackedVector3Array = []
			var widths: PackedFloat32Array = []
			for step in STEPS * 2 + 1:
				var along := 0.5 * step / (STEPS * 2)
				var turn := along * TWISTS + strand * TAU / tones.size()
				path.append(Vector3(cos(turn) * RADIUS * 0.7, sin(turn) * RADIUS * 0.7 - SAG * 4.0 * along * (1.0 - along), -along))
				widths.append(RADIUS * 0.62)
			part.sweep(path, widths, tones[strand], Vector3.UP, 1.0, SIDES)
		_halves[color] = part.mesh()
	return _halves[color]
