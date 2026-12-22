class_name FigureVisual
extends ActorVisual
## The built-in look: a figure assembled and animated in code.

const RESPONSE := 26.0
const STRIDE := 10.5

var _rig: FigureRig
var _rest: Dictionary = {}
var _clip: PoseClip
var _clip_time := 0.0
var _clip_length := 1.0
var _clip_contact := 0.5
var _action_speed := 1.0
var _pace := 0.0
var _airborne := false
var _helpless := false
var _defeated := false
var _phase := 0.0
var _breath := randf() * TAU
var _flash := StandardMaterial3D.new()
var _flash_left := 0.0
var _meshes: Array[MeshInstance3D] = []


func configure(definition: ActorDefinition, tint: Color) -> void:
	var look := definition.figure if definition.figure else FigureDefinition.new()
	_rig = FigureBuilder.build(look, tint)
	add_child(_rig)
	_rest = PoseLibrary.rest_for(look.weapon)
	_meshes.assign(_rig.find_children("*", "MeshInstance3D", true, false))
	_flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_pose(_locomotion(), 1.0)


func play_action(animation: StringName, seconds: float, contact: float) -> void:
	_clip = PoseLibrary.find(animation)
	_clip_time = 0.0
	_clip_length = seconds
	_clip_contact = clampf(contact, 0.02, seconds - 0.02)


func stop_action() -> void:
	_clip = null


func set_action_speed(speed: float) -> void:
	_action_speed = speed


func set_motion(pace: float, airborne: bool) -> void:
	_pace = pace
	_airborne = airborne


func set_helpless(helpless: bool) -> void:
	_helpless = helpless


func play_defeat() -> void:
	_defeated = true
	_clip = null
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_rig, "rotation:x", PI / 2.0, 0.45)
	tween.parallel().tween_property(_rig, "position:y", 0.2, 0.45)


func flash(color: Color, seconds: float) -> void:
	_flash.albedo_color = color
	_flash_left = seconds
	_set_overlay(_flash)


func _process(delta: float) -> void:
	if _rig == null:
		return
	_fade_flash(delta)
	_breath += delta * 2.2
	_phase = fmod(_phase + delta * STRIDE * maxf(_pace, 0.4), TAU)
	_pose(_current_pose(delta), 1.0 - exp(-RESPONSE * delta))


func _current_pose(delta: float) -> Dictionary:
	if _defeated:
		return { &"arm_r": Vector3(0, 0, 60), &"arm_l": Vector3(0, 0, -60) }
	if _helpless:
		return _dazed()
	if _clip:
		_clip_time += delta * _action_speed
		return _clip.sample(_clip_progress(), _rest)
	return _airborne_pose() if _airborne else _locomotion()


## Stretches the clip so its contact key falls on the ability's first cue.
func _clip_progress() -> float:
	if _clip_time <= _clip_contact:
		return _clip_time / _clip_contact * PoseClip.CONTACT
	var after := (_clip_time - _clip_contact) / (_clip_length - _clip_contact)
	return minf(PoseClip.CONTACT + after * (1.0 - PoseClip.CONTACT), 1.0)


func _locomotion() -> Dictionary:
	var pose := _rest.duplicate()
	var lean: Vector3 = pose.get(&"torso", Vector3.ZERO)
	if _pace < 0.08:
		pose[&"torso"] = lean + Vector3(sin(_breath) * 1.6, 0, 0)
		pose[&"leg_l"] = Vector3(8, 0, -4)
		pose[&"shin_l"] = Vector3(-10, 0, 0)
		pose[&"leg_r"] = Vector3(-8, 0, 4)
		pose[&"shin_r"] = Vector3(-6, 0, 0)
		return pose
	var stride := minf(_pace, 1.3)
	var swing := sin(_phase)
	pose[&"torso"] = lean + Vector3(-11 * stride, swing * 9 * stride, 0)
	pose[&"leg_l"] = Vector3(swing * 46 * stride, 0, 0)
	pose[&"leg_r"] = Vector3(-swing * 46 * stride, 0, 0)
	pose[&"shin_l"] = Vector3(-14 - maxf(-cos(_phase), 0.0) * 72 * stride, 0, 0)
	pose[&"shin_r"] = Vector3(-14 - maxf(cos(_phase), 0.0) * 72 * stride, 0, 0)
	pose[&"arm_l"] = (pose[&"arm_l"] as Vector3) + Vector3(-swing * 32 * stride, 0, 0)
	pose[&"arm_r"] = (pose[&"arm_r"] as Vector3) + Vector3(swing * 22 * stride, 0, 0)
	pose[&"lift"] = Vector3(0, absf(cos(_phase)) * 0.06 * stride - 0.03, 0)
	return pose


func _airborne_pose() -> Dictionary:
	return _rest.merged({
		&"leg_l": Vector3(48, 0, 0), &"shin_l": Vector3(-70, 0, 0),
		&"leg_r": Vector3(-8, 0, 0), &"shin_r": Vector3(-50, 0, 0),
		&"arm_l": Vector3(30, 0, -70), &"arm_r": Vector3(30, 0, 60),
	}, true)


func _dazed() -> Dictionary:
	return {
		&"lift": Vector3(0, -0.12, 0), &"torso": Vector3(-24, 0, sin(_breath * 2.0) * 7.0),
		&"head": Vector3(-28, 0, sin(_breath * 2.0 + 0.8) * 10.0),
		&"arm_l": Vector3(26, 0, -6), &"arm_r": Vector3(26, 0, 6),
		&"leg_l": Vector3(26, 0, -6), &"shin_l": Vector3(-44, 0, 0),
		&"leg_r": Vector3(14, 0, 6), &"shin_r": Vector3(-36, 0, 0),
	}


func _pose(pose: Dictionary, weight: float) -> void:
	for joint: StringName in _rig.joints:
		var degrees: Vector3 = pose.get(joint, Vector3.ZERO)
		var wanted := Quaternion.from_euler(degrees * PI / 180.0)
		var node := _rig.joints[joint]
		node.quaternion = node.quaternion.slerp(wanted, weight)
	var lift: Vector3 = pose.get(PoseClip.LIFT, Vector3.ZERO)
	var hips := _rig.joints[FigureRig.HIPS]
	hips.position = hips.position.lerp(Vector3.UP * FigureRig.HIP_HEIGHT + lift, weight)


func _fade_flash(delta: float) -> void:
	if _flash_left <= 0.0:
		return
	_flash_left -= delta
	if _flash_left <= 0.0:
		_set_overlay(null)


func _set_overlay(material: Material) -> void:
	for mesh in _meshes:
		mesh.material_overlay = material
