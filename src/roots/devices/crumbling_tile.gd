class_name CrumblingTile
extends RoomDevice
## A tile over a pit that holds the team for a moment only. Foes know better than to break it, but
## they fall with it. After a while another one slides into its place.

const HOLDS := 0.75
const GONE := 4.5
const THICK := 0.45
const SHAKE := 0.045
const DROP := 7.0
const TONE := Color("8d7466")
const CRACK := Color("4a3b3f")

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
		var part := PartMesh.new().box(size, TONE, Vector3.DOWN * THICK / 2.0)
		for crack: Array in [[1.5, 0.3, 0.2, 28.0], [0.9, -0.4, 0.35, -50.0], [0.8, 0.35, -0.5, 75.0], [0.7, -0.5, -0.45, 10.0]]:
			part.box(Vector3(crack[0], 0.02, 0.05), CRACK, Vector3(crack[1], 0.0, crack[2]), Vector3(0, crack[3], 0))
		_shape = part.mesh()
	_slab = seen(_shape, WorldMaterial.stone(0.0))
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
