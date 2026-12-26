class_name DeepLid
extends Node3D
## Closes the opening in the floor of the hall. It is made of three slabs, one for each wing, whose
## emblems light up when it is finished. With the third, all of them give way.

signal opened

const STONE := Color("5c5168")
const THICK := 0.9
const DARK := 0.12
const LIT := 1.4
const SECONDS := 2.6

var is_open := false

var _slabs: Dictionary[StringName, AnimatableBody3D] = {}
var _skins: Dictionary[StringName, Array] = {}
var _done: Array[StringName] = []


func _init(wings: Array[WingDefinition]) -> void:
	for index in wings.size():
		_add_slab(wings[index], index, wings.size())


func show_finished(wing: StringName, at_once := false) -> void:
	_done.append(wing)
	for skin: GlowSkin in _skins[wing]:
		skin.turn(LIT, self, 0.0 if at_once else 1.2)
	if _done.size() == _slabs.size():
		_open(at_once)


func _open(at_once: bool) -> void:
	is_open = true
	var late := 0.0
	for wing in _slabs:
		var slab := _slabs[wing]
		if at_once:
			slab.queue_free()
			continue
		var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_interval(1.4 + late)
		tween.tween_property(slab, "position:y", -THICK / 2.0 - 1.4, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(slab, "position:x", 14.0, SECONDS).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(slab.queue_free)
		late += 0.5
	opened.emit()


func _add_slab(wing: WingDefinition, index: int, count: int) -> void:
	var size := Vector3(RootsHall.OPENING * 2.0, THICK, RootsHall.OPENING * 2.0 / count)
	var slab := AnimatableBody3D.new()
	slab.sync_to_physics = false
	slab.collision_layer = Stonework.LAYERS
	slab.collision_mask = 0
	slab.position = Vector3(0, -THICK / 2.0, (index - (count - 1) / 2.0) * size.z)
	slab.add_child(RoomDevice.seen(PartMesh.new().box(size - Vector3(0, 0, 0.06), STONE.lightened(0.06 * index), Vector3.ZERO).mesh(), WorldMaterial.stone(0.0)))
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	slab.add_child(collider)
	_skins[wing.id] = []
	for side: Array in [[-1.0, wing.shown], [1.0, wing.hidden]]:
		var skin := GlowSkin.new(EmblemCatalog.color_of(side[1]), DARK)
		var glyph := RoomDevice.seen(EmblemGlyph.mesh(side[1]), skin.material)
		glyph.rotation.x = -PI / 2.0
		glyph.scale = Vector3.ONE * 1.9
		glyph.position = Vector3(side[0] * 2.2, THICK / 2.0 + 0.02, 0)
		slab.add_child(glyph)
		_skins[wing.id].append(skin)
	_slabs[wing.id] = slab
	add_child(slab)
