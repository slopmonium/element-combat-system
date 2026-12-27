class_name Lever
extends RoomDevice
## A lever that can be pulled over again and again.

signal pulled

const LEAN := deg_to_rad(38.0)
const SECONDS := 0.35

var _arm := Node3D.new()
var _usable := Usable.new()
var _is_over := false


func _init(color: Color) -> void:
	add_child(seen(PartMesh.new().box(Vector3(0.9, 0.5, 0.7), Portcullis.IRON, Vector3(0, 0.25, 0)).mesh(), WorldMaterial.stone(0.0)))
	_arm.add_child(seen(PartMesh.new().limb(0.06, 1.2, Portcullis.IRON.lightened(0.2), Vector3(0, 0.6, 0)).mesh(), WorldMaterial.stone(0.0)))
	_arm.add_child(seen(PartMesh.new().ball(0.16, Color.WHITE, Vector3(0, 1.2, 0)).mesh(), GlowSkin.new(color, 1.0).material))
	_arm.add_child(_shine(color))
	_arm.position.y = 0.4
	_arm.rotation.z = LEAN
	add_child(_arm)
	_usable.prompt = "Pull the lever"
	_usable.position.y = 1.0
	_usable.used.connect(_pull)
	add_child(_usable)


## The light of its knob, in the colour of the gates that it moves.
static func _shine(color: Color) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = LampStrength.of(5.0)
	light.omni_range = 5.5
	light.position.y = 1.4
	return light


func _pull() -> void:
	_is_over = not _is_over
	tell(Deed.CLANK)
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(_arm, "rotation:z", -LEAN if _is_over else LEAN, SECONDS)
	pulled.emit()
