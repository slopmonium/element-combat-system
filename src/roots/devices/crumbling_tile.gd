class_name CrumblingTile
extends RoomDevice
## A woven mat over a pit that holds the team for a moment only. Foes know better than to break it, but
## they fall with it. After a while it has grown back.

const HOLDS := 0.75
const GONE := 4.5
const THICK := 0.45
const SHAKE := 0.045
const DROP := 7.0
const TONE := Color("a9835f")

enum State { WHOLE, CRACKING, GONE }

var state := State.WHOLE

var _left := 0.0
var _slab: MeshInstance3D
var _body := StaticBody3D.new()
var _collider := CollisionShape3D.new()

static var _shape: ArrayMesh


func _init() -> void:
	var size := Vector3(RootsPlan.TILE - 0.06, THICK, RootsPlan.TILE - 0.06)
	if _shape == null:
		_shape = _woven(size)
	_slab = seen(_shape, WorldMaterial.living_wood())
	add_child(_slab)
	var box := BoxShape3D.new()
	box.size = size
	_collider.shape = box
	_collider.position.y = -THICK / 2.0
	_body.collision_layer = Stonework.LAYERS
	_body.collision_mask = 0
	_body.add_child(_collider)
	add_child(_body)


func _physics_process(delta: float) -> void:
	match state:
		State.WHOLE:
			var at := walker()
			if at.is_finite() and maxf(absf(at.x), absf(at.z)) < RootsPlan.TILE / 2.0 and at.y > -0.3 and team.active.motor.is_grounded():
				state = State.CRACKING
				_left = HOLDS
				tell(Deed.CRACK)
		State.CRACKING:
			_left -= delta
			_slab.position = Vector3(randf_range(-SHAKE, SHAKE), -0.04, randf_range(-SHAKE, SHAKE))
			if _left <= 0.0:
				_fall()
		State.GONE:
			_left -= delta
			if _left <= 0.0:
				_come_back()


func _fall() -> void:
	state = State.GONE
	_left = GONE
	_collider.disabled = true
	tell(Deed.CRASH)
	var tween := create_tween()
	tween.tween_property(_slab, "position:y", -DROP, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_slab.hide)


## Rises from below, and pushes nobody: whoever is in the pit is gone long since.
func _come_back() -> void:
	state = State.WHOLE
	_collider.disabled = false
	_slab.show()
	create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(_slab, "position", Vector3.ZERO, 0.3).from(Vector3.DOWN * 1.5)


## Rods one way and the other, over and under each other, with gaps through which one sees the dark.
static func _woven(size: Vector3) -> ArrayMesh:
	const RODS := 6
	var part := PartMesh.new().box(Vector3(size.x - 0.1, 0.05, size.z - 0.1), TONE.darkened(0.62), Vector3.DOWN * 0.2)
	var wide := size.x / RODS
	for rod in RODS:
		var at := (rod + 0.5) * wide - size.x / 2.0
		part.box(Vector3(size.x, 0.09, wide * 0.72), TONE.darkened(0.12 * (rod % 3)), Vector3(0, -0.12, at))
		for piece in RODS:
			var along := (piece + 0.5) * wide - size.z / 2.0
			var over := (rod + piece) % 2 == 0
			part.box(Vector3(wide * 0.72, 0.09, wide * 1.04), TONE.lightened(0.1).darkened(0.1 * ((rod + piece * 2) % 3)), Vector3(at, -0.05 if over else -0.17, along))
	return part.mesh()
