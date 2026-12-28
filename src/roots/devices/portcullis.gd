class_name Portcullis
extends RoomDevice
## A grate that slides up out of the floor and back into it. It waits for whoever stands in its way.

const HIGH := 4.4
const SECONDS := 0.8
const IRON := Color("6f6879")
const BAR := 0.14
const PLATE_SHINE := 0.9

var is_open := false

var _wide: float
var _high: float
var _grate := AnimatableBody3D.new()
var _slide: Tween


## It spans [param wide] metres along X.
func _init(wide: float, crest := Color.TRANSPARENT, high := HIGH, tone := IRON) -> void:
	_wide = wide
	_high = high
	_grate.collision_layer = Ground.SOLID | Barrier.LAYER # the camera looks through it
	_grate.collision_mask = 0
	_grate.sync_to_physics = false
	_add_bars(crest, tone)
	add_child(_grate)
	set_physics_process(false)


func move(open: bool, at_once := false) -> void:
	is_open = open
	if at_once:
		_grate.position.y = _height()
		return
	set_physics_process(true)


func _physics_process(_delta: float) -> void:
	if not is_open and battle and not those_within(Vector3(_wide / 2.0, _high, 0.9)).is_empty():
		return
	set_physics_process(false)
	tell(Deed.GRIND)
	if _slide:
		_slide.kill()
	_slide = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE)
	_slide.tween_property(_grate, "position:y", _height(), SECONDS)


func _height() -> float:
	return -_high - 0.1 if is_open else 0.0


func _add_bars(crest: Color, tone: Color) -> void:
	var bars := PartMesh.new()
	var count := ceili(_wide / 0.42)
	for index in count + 1:
		bars.box(Vector3(BAR, _high, BAR), tone, Vector3((float(index) / count - 0.5) * (_wide - BAR), _high / 2.0, 0))
	for rail in 4:
		bars.box(Vector3(_wide, BAR, BAR * 1.3), tone.lightened(0.1), Vector3(0, 0.5 + rail * (_high - 0.8) / 3.0, 0))
	_grate.add_child(seen(bars.mesh(), WorldMaterial.bars()))
	if crest.a > 0.0:
		var plate := seen(PartMesh.new().box(Vector3(0.42, 0.42, BAR * 2.4), crest, Vector3(0, 2.3, 0), Vector3(0, 0, 45)).mesh(), WorldMaterial.bars(PLATE_SHINE))
		_grate.add_child(plate)
	var shape := BoxShape3D.new()
	shape.size = Vector3(_wide, _high, 0.3)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = _high / 2.0
	_grate.add_child(collider)
