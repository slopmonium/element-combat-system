class_name ModelVisual
extends ActorVisual
## Shows an imported model that has an AnimationPlayer.
##
## To use a real model: make a scene with this script on the root, put the model under it
## facing -Z, assign its AnimationPlayer, map the game's action names to its clips, and set
## the scene as [member ActorDefinition.visual].

@export var animation_player: AnimationPlayer
## Action name (see AbilityDefinition.animation) to clip name. Unmapped actions use a clip
## with the action's own name if there is one.
@export var action_clips: Dictionary[StringName, StringName] = {}
@export var idle_clip: StringName = &"idle"
@export var run_clip: StringName = &"run"
@export var fall_clip: StringName = &"fall"
@export var stagger_clip: StringName = &"stagger"
@export var defeat_clip: StringName = &"defeat"
@export var blend_time := 0.12

var _acting := false
var _helpless := false
var _defeated := false
var _clip_speed := 1.0
var _action_speed := 1.0
var _flash_material := StandardMaterial3D.new()


func configure(_definition: ActorDefinition, _tint: Color) -> void:
	_flash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func play_action(animation: StringName, seconds: float, _cues: PackedFloat32Array) -> void:
	var clip: StringName = action_clips.get(animation, animation)
	if not animation_player.has_animation(clip):
		return
	_acting = true
	_clip_speed = animation_player.get_animation(clip).length / seconds
	animation_player.play(clip, blend_time, _clip_speed * _action_speed)


func stop_action() -> void:
	_acting = false


func set_action_speed(speed: float) -> void:
	_action_speed = speed


func set_motion(pace: float, airborne: bool) -> void:
	if _acting or _helpless or _defeated:
		return
	if airborne:
		_loop(fall_clip, 1.0)
	elif pace > 0.1:
		_loop(run_clip, pace)
	else:
		_loop(idle_clip, 1.0)


func set_helpless(helpless: bool) -> void:
	_helpless = helpless
	if helpless and not _defeated:
		_loop(stagger_clip, 1.0)


func play_defeat() -> void:
	_defeated = true
	_loop(defeat_clip, 1.0)


func flash(color: Color, seconds: float) -> void:
	_flash_material.albedo_color = color
	_set_overlay(_flash_material)
	await get_tree().create_timer(seconds).timeout
	_set_overlay(null)


func _loop(clip: StringName, speed: float) -> void:
	if animation_player.has_animation(clip):
		animation_player.play(clip, blend_time, speed)


func _set_overlay(material: Material) -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = material
