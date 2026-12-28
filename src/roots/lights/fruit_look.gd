class_name FruitLook
extends RoomLamp
## A bunch of fruit that glows: dim and cold while nobody is at home, bright and warm once it is woken.

const COLD := Color("7d8cff")
const WARM := Color("ff9a3e")
const COLD_SKIN := 0.95
const WARM_SKIN := 0.95
## How much of its strength it has while it sleeps.
const ASLEEP := 0.7
const SECONDS := 1.4
const PACE := 1.1
const SWAY := 0.05
const LEAF := Color("6d6a4a")

var _skin := GlowSkin.new(COLD, COLD_SKIN)
var _light := OmniLight3D.new()
var _bunch := Node3D.new()
var _strength: float
## How awake it is, from 0 to 1.
var _warmth := 0.0
var _wakes := false
var _age := randf() * 9.0
var _tween: Tween

static var _fruits: Dictionary[int, ArrayMesh] = {}
static var _leaves: Dictionary[int, ArrayMesh] = {}


## [param count] fruits, each about [param size] metres wide.
func _init(count: int, size: float, reach: float, strength: float) -> void:
	_strength = strength
	if count not in _fruits:
		_grow(count)
	var glowing := RoomDevice.seen(_fruits[count], _skin.material)
	glowing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bunch.add_child(glowing)
	_bunch.add_child(RoomDevice.seen(_leaves[count], WorldMaterial.living_wood()))
	_bunch.scale = Vector3.ONE * size
	add_child(_bunch)
	_light.omni_range = reach
	_light.shadow_enabled = false
	add_child(_light)
	_show()


func warm(awake: bool, at_once := false) -> void:
	if awake == _wakes and not at_once:
		return
	_wakes = awake
	var wanted := 1.0 if awake else 0.0
	if _tween:
		_tween.kill()
	if at_once or not is_inside_tree():
		_warmth = wanted
	else:
		_tween = create_tween().set_trans(Tween.TRANS_SINE)
		_tween.tween_property(self, "_warmth", wanted, SECONDS)


func is_warm() -> bool:
	return _wakes


func _process(delta: float) -> void:
	_age += delta * PACE
	_bunch.rotation = Vector3(sin(_age), 0, sin(_age * 0.73 + 1.0)) * SWAY
	_show()


func _show() -> void:
	var color := COLD.lerp(WARM, _warmth)
	_skin.tint(color)
	_skin.material.emission_energy_multiplier = lerpf(COLD_SKIN, WARM_SKIN, _warmth) * (1.0 + 0.06 * sin(_age * 1.7))
	_light.light_color = color
	_light.light_energy = _strength * lerpf(ASLEEP, 1.0, _warmth) * share
	_light.visible = share > 0.01


## They hang from 0. Each is about a metre wide, with a cap of leaves.
static func _grow(count: int) -> void:
	var fruits := PartMesh.new()
	var work := Masonry.new()
	for index in count:
		var angle := TAU * index / maxi(count - 1, 1)
		var out := 0.0 if index == 0 else 0.78
		var low := 1.35 if index == 0 else 0.75 + 0.28 * (index % 2)
		var at := Vector3(cos(angle) * out, -low, sin(angle) * out)
		var size := 1.0 if index == 0 else 0.72
		fruits.merge(PartMesh.new().loft([[-0.62, 0.02, 0.02], [-0.4, 0.3, 0.3], [-0.05, 0.47, 0.47], [0.25, 0.36, 0.36], [0.42, 0.1, 0.1]], Color.WHITE, 9), Transform3D(Basis.from_scale(Vector3.ONE * size), at))
		RootWork.twig(work, at + Vector3.UP * 0.35 * size, Vector3(0, 0.1, 0), 0.05, RootWork.TWIGS[1])
		for leaf in 4:
			var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * leaf / 4.0 + index) * size
			work.shape(PartMesh.new().strand(at + Vector3.UP * 0.42 * size, at + way * 0.42 + Vector3.UP * 0.4 * size, at + way * 0.56 + Vector3.UP * 0.02, 0.17 * size, LEAF, Vector3.UP, 0.25))
	_fruits[count] = fruits.mesh()
	_leaves[count] = work.part.mesh()
