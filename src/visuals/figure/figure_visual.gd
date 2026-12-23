class_name FigureVisual
extends PosedVisual
## The built-in look: a figure assembled and animated in code.

var _rig: FigureRig
var _solver: PoseSolver
var _sway: FigureSway
var _bearing: Bearing
var _weapon: FigureDefinition.Weapon
var _size := 1.0


func configure(definition: ActorDefinition, tint: Color) -> void:
	var look := definition.figure if definition.figure else FigureDefinition.new()
	var stance := PoseLibrary.stance_for(look.weapon)
	_weapon = look.weapon
	_size = look.size
	_material = FigureMaterial.new(look, tint)
	_rig = FigureBuilder.build(look, _material)
	_solver = PoseSolver.new(_rig, stance.fit)
	_bearing = Bearing.new(stance, _carriage)
	_bearing.stepped.connect(stepped.emit)
	_shown = stance.ready
	_solver.apply(stance.ready)
	add_child(_rig)
	_sway = FigureSway.new(look)
	_rig.add_child(_sway)


func _find(animation: StringName) -> Clip:
	return PoseLibrary.find(animation, _weapon)


func _idle(delta: float) -> Pose:
	return _bearing.pose(_inertia.velocity / _size, delta)


func _show(pose: Pose, offset: Vector3, delta: float) -> void:
	_solver.apply((pose as FigurePose).yielding(_inertia))
	_rig.position = offset
	_sway.advance(delta)


func _sweeps_at(clip: Clip, beat: float) -> Array[Sweep]:
	return SweepFinder.find(clip as PoseClip, beat, _weapon)
