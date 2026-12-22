class_name FigureVisual
extends ActorVisual
## The built-in look: a figure assembled and animated in code.

const INTO_ACTION := 0.06
const OUT_OF_ACTION := 0.20
const DEFEAT_SECONDS := 1.0
## A struck figure trembles for this long, even while time stands still.
const TREMBLE_SECONDS := 0.10
const TREMBLE_WIDTH := 0.035

var _rig: FigureRig
var _solver: PoseSolver
var _sway: FigureSway
var _material: FigureMaterial
var _bearing: Bearing
var _inertia := Inertia.new()
var _weapon: FigureDefinition.Weapon
var _size := 1.0
var _defeated := false

var _clip: PoseClip
var _elapsed := 0.0
var _cues: PackedFloat32Array = []
var _length := 1.0
var _action_speed := 1.0

var _shown: FigurePose
var _before: FigurePose
var _change_left := 0.0
var _change_length := 1.0
var _tremble := Vector3.ZERO
var _tremble_left := 0.0
var _tremble_time := Stopwatch.new()


func configure(definition: ActorDefinition, tint: Color) -> void:
	var look := definition.figure if definition.figure else FigureDefinition.new()
	var stance := PoseLibrary.stance_for(look.weapon)
	_weapon = look.weapon
	_size = look.size
	_material = FigureMaterial.new(look, tint)
	_rig = FigureBuilder.build(look, _material)
	_solver = PoseSolver.new(_rig, stance.fit)
	_bearing = Bearing.new(stance)
	_bearing.stepped.connect(stepped.emit)
	_shown = stance.ready
	_solver.apply(_shown)
	add_child(_rig)
	_sway = FigureSway.new(look)
	_rig.add_child(_sway)


func play_action(animation: StringName, seconds: float, cues: PackedFloat32Array) -> void:
	_begin_change(minf(INTO_ACTION, cues[0] * 0.4 if not cues.is_empty() else INTO_ACTION))
	_clip = PoseLibrary.find(animation, _weapon)
	_elapsed = 0.0
	_length = seconds
	_cues = cues


func stop_action() -> void:
	if _clip == null or _defeated:
		return
	_begin_change(OUT_OF_ACTION)
	_clip = null


func set_action_speed(speed: float) -> void:
	_action_speed = speed


func set_motion(pace: float, airborne: bool) -> void:
	_bearing.is_walking = pace > 0.06
	_bearing.airborne = airborne


func set_helpless(helpless: bool) -> void:
	_bearing.reeling = helpless


func play_defeat() -> void:
	play_action(&"defeat", DEFEAT_SECONDS, [])
	_action_speed = 1.0
	_defeated = true


func flash(color: Color, seconds: float) -> void:
	_material.flash(color, seconds)


func sweeps() -> Array[Sweep]:
	if _clip == null or _clip.beats.is_empty():
		return []
	return SweepFinder.find(_clip, _clip.beat_near(_clip.progress(_elapsed, _cues, _length)), _weapon)


func recoil(push: Vector3) -> void:
	var local := global_basis.orthonormalized().inverse() * push
	_inertia.take_blow(local)
	_tremble = local.normalized() * TREMBLE_WIDTH * minf(push.length(), 1.5)
	_tremble_left = TREMBLE_SECONDS


func _process(delta: float) -> void:
	if _rig == null or not is_visible_in_tree():
		return
	_material.advance(delta, _defeated)
	_inertia.observe(global_transform, delta)
	_shown = _changing(_wanted(delta), delta)
	_solver.apply(_inertia.applied(_shown))
	_rig.position = _trembling(_tremble_time.lap())
	_sway.advance(delta)


func _wanted(delta: float) -> FigurePose:
	var idle := _bearing.pose(_inertia.velocity / _size, delta)
	if _clip == null or (_bearing.reeling and not _defeated):
		return idle
	_elapsed += delta * _action_speed
	return _clip.sample(_clip.progress(_elapsed, _cues, _length))


func _begin_change(seconds: float) -> void:
	_before = _shown.unwound()
	_change_length = maxf(seconds, 0.01)
	_change_left = _change_length


## Carries over from what was shown before.
func _changing(wanted: FigurePose, delta: float) -> FigurePose:
	if _change_left <= 0.0:
		return wanted
	_change_left -= delta
	return _before.blended(wanted, smoothstep(0.0, 1.0, 1.0 - maxf(_change_left, 0.0) / _change_length))


func _trembling(delta: float) -> Vector3:
	if _tremble_left <= 0.0:
		return Vector3.ZERO
	_tremble_left -= delta
	return _tremble * sin(_tremble_left * 190.0) * maxf(_tremble_left, 0.0) / TREMBLE_SECONDS
