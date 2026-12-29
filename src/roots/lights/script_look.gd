class_name ScriptLook
extends RoomLamp
## Lines of writing on a dark slab. They are hardly there until something wakes them, and then one can
## read by their light.

const SIZE := Vector2(3.0, 1.5)
const SLATE := Color("453d5e")
const FRAME := Color("8a7f9e")
const LINES := 4
const ASLEEP := Color("5a4f8c")
const AWAKE := Color("d9c4ff")
const DIM := 0.3
const BRIGHT := 1.7
const REACH := 11.0
const STRENGTH := 18.0
const SECONDS := 1.1

static var _slab: ArrayMesh
static var _writings: Array[ArrayMesh] = []

var _skin := GlowSkin.new(ASLEEP, DIM)
var _light := OmniLight3D.new()
## From 0 to 1.
var _woken := 0.0
var _wakes := false
var _tween: Tween


func _init() -> void:
	if _slab == null:
		_carve()
	add_child(RoomDevice.seen(_slab, WorldMaterial.stone(0.0)))
	var writing := RoomDevice.seen(_writings.pick_random(), _skin.material)
	writing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	writing.position.z = 0.1
	add_child(writing)
	_light.omni_range = REACH
	_light.light_color = AWAKE
	_light.position.z = 1.4
	add_child(_light)


func warm(awake: bool, at_once := false) -> void:
	if awake == _wakes and not at_once:
		return
	_wakes = awake
	if _tween:
		_tween.kill()
	if at_once or not is_inside_tree():
		_woken = 1.0 if awake else 0.0
	else:
		_tween = create_tween().set_trans(Tween.TRANS_SINE)
		_tween.tween_property(self, "_woken", 1.0 if awake else 0.0, SECONDS)


func is_warm() -> bool:
	return _wakes


func _process(_delta: float) -> void:
	_skin.tint(ASLEEP.lerp(AWAKE, _woken))
	_skin.material.emission_energy_multiplier = lerpf(DIM, BRIGHT, _woken)
	_light.light_energy = LampStrength.of(STRENGTH) * _woken * share
	_light.visible = _light.light_energy > 0.01


static func _carve() -> void:
	var part := PartMesh.new().box(Vector3(SIZE.x + 0.3, SIZE.y + 0.3, 0.14), SLATE, Vector3.ZERO)
	for end: float in [-1.0, 1.0]:
		part.box(Vector3(SIZE.x + 0.5, 0.13, 0.22), FRAME, Vector3(0, end * (SIZE.y / 2.0 + 0.17), 0.02))
		part.box(Vector3(0.13, SIZE.y + 0.4, 0.2), FRAME, Vector3(end * (SIZE.x / 2.0 + 0.17), 0, 0.02))
	_slab = part.mesh()
	var chance := RandomNumberGenerator.new()
	for index in 3:
		chance.seed = 20 + index
		_writings.append(ScriptWork.lines(SIZE * Vector2(0.92, 0.9), LINES, chance).mesh())
