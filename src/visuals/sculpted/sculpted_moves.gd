class_name SculptedMoves
extends RefCounted
## Everything a model from Blender can do, read once for all who look like it.

const READY := &"ready"

static var _known: Dictionary[PackedScene, SculptedMoves] = {}

var joints: JointTree

var _clips: Dictionary[StringName, SculptedClip] = {}


## [param even_weapon] says that what is in the right hand looks the same after half a turn.
static func of(model: PackedScene, cloth: Array[SwayFabric], even_weapon: bool) -> SculptedMoves:
	if not _known.has(model):
		_known[model] = SculptedMoves.new(model, cloth, even_weapon)
	return _known[model]


func _init(model: PackedScene, cloth: Array[SwayFabric], even_weapon: bool) -> void:
	var body := model.instantiate()
	var skeleton: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var player: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
	joints = JointTree.new(skeleton, cloth.map(func(fabric: SwayFabric) -> String: return fabric.title))
	if even_weapon:
		joints.even_items.append(joints.number_of(JointTree.ITEM_R))
	var about: Dictionary = skeleton.get_parent().get_meta(&"extras")["moves"]
	for title in player.get_animation_list():
		_clips[StringName(title)] = SculptedClip.new(player.get_animation(title), joints, about[title])
	body.free()


func has(title: StringName) -> bool:
	return _clips.has(title)


func titles() -> Array[StringName]:
	return _clips.keys()


func find(title: StringName) -> SculptedClip:
	return _clips.get(title, _clips[READY])
