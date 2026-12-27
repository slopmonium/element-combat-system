class_name SculptedVisual
extends PosedVisual
## A character modelled and animated in Blender. The .blend files are in art/figures, and
## tools/figures/figure.py exports the [member model]. Cloth and hair have joints in there
## but swing by themselves here.
##
## The figure in the actor's definition still says which weapon it holds, its eyes and size.

const DEFEAT := &"defeat"
## Instead of that for whoever already lies on the ground, which only those have who fly.
const DEFEAT_LYING := &"defeat_lying"
const STEPS := 6
## How wide the dark spot under a body is that floats, in radii.
const SHADE_WIDTH := 3.6
## How much of a weapon's path around a blow counts, in seconds either way.
const AROUND := 0.04
## From the chest's joint to the middle of the chest.
const HEART := Vector3(0, 0.23, 0)

@export var model: PackedScene
@export var cloth: Array[SwayFabric] = []
## What is simulated as cloth instead of swinging, from the innermost layer outward.
@export var drapes: Array[DrapeFabric] = []
## Whether the weapon looks the same after half a turn about its length, as one with two edges does.
@export var even_weapon := false
## For whoever throws what is in the right hand: seconds until the next one is at hand.
@export var next_at_hand := 0.5
## It never touches the ground: nobody hears it walk, and there is a dark spot underneath it.
@export var floats := false
@export_group("Beasts")
## What it strikes with if it holds nothing: joints, and how far along each the part that hits is, in metres.
@export var strikers: Dictionary[StringName, float] = {}
@export var on_all_fours := false
## How much its body gives way to blows and sudden stops. A heavy one with short legs gives less, or its feet
## would leave the ground.
@export_range(0.0, 1.0) var give := 1.0
## Where the lips meet while the mouth is shut, on the body as it was modelled. Its lower half belongs to
## the joint "jaw".
@export var lips := Vector3.ZERO

var _moves: SculptedMoves
var _growth := 1.0
var _body: Node3D
var _skeleton: Skeleton3D
var _bearing: SculptedBearing
var _give: JointGive
var _sidling: Sidling
var _sway: SculptedSway
var _grip: SculptedGrip
var _drapes: Array[SculptedDrape] = []
var _look: FigureDefinition
var _face: FaceShapes # null for a face that is drawn
var _asked: StringName # an expression somebody asked for
var _shell: SculptedShell # null for whoever has none
var _shade: GroundShade # null for whoever stands on the ground
var _away: Array[int] = [] # joints that are not in their place now


func prepare() -> void:
	moves()
	var body := model.instantiate()
	for shape: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if not _is_face(shape):
			ShadowShape.of(shape.mesh, _title(shape))
		if SculptedShell.is_shell(shape):
			ShellPieces.of(shape)
	body.free()


func configure(definition: ActorDefinition, tint: Color) -> void:
	_look = definition.figure if definition.figure else FigureDefinition.new()
	_moves = moves()
	_give = JointGive.new(_moves.joints, planted(), give)
	_sidling = Sidling.new(_moves.joints, planted())
	_bearing = SculptedBearing.new(_moves, _carriage, _sidling)
	if not floats:
		_bearing.stepped.connect(stepped.emit)
	else:
		_shade = GroundShade.new(definition.radius * SHADE_WIDTH)
		add_child(_shade)
	_material = FigureMaterial.new(_look, tint)
	_body = model.instantiate()
	grow(1.0)
	_skeleton = _body.find_children("*", "Skeleton3D", true, false)[0]
	for shape: MeshInstance3D in _body.find_children("*", "MeshInstance3D", true, false):
		shape.material_override = _material
		_throw_shadow(shape)
	_face = FaceShapes.found_in(_body)
	_shell = SculptedShell.found_in(_body)
	_bearing.shell = _shell
	_grip = SculptedGrip.new(_skeleton)
	_shown = _moves.find(SculptedMoves.READY).sample(0.0)
	_pose_skeleton(_shown as JointPose)
	add_child(_body)
	_sway = SculptedSway.new(_skeleton, cloth, _look)
	_skeleton.add_child(_sway)
	_drape_over(_skeleton)


func grow(factor: float) -> void:
	_growth = factor
	_body.scale = Vector3.ONE * _look.size * factor


## The limbs that it stands on.
func planted() -> Array:
	if floats:
		return []
	return JointGive.LEGS + JointGive.FORELEGS if on_all_fours else JointGive.LEGS


func moves() -> SculptedMoves:
	return SculptedMoves.of(model, _swinging(), even_weapon)


func pull_face(expression: StringName) -> void:
	_asked = expression


func let_go() -> void:
	_grip.let_go(next_at_hand)


func shed(tint: Color) -> void:
	if _shell == null or _shell.is_gone:
		return
	var heart := joint(JointTree.TORSO) * HEART
	for piece in _shell.burst(heart, _carried_from_rest, FigureMaterial.for_prop(_material.get_shader_parameter(&"tint"))):
		add_child(piece)
	_material.tinge(tint)


func throw_no_shadow() -> void:
	if _shade:
		_shade.hide()
	for shape: MeshInstance3D in _body.find_children("*", "MeshInstance3D", true, false):
		if shape.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			shape.hide()
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func ride_wind(opened: float, freed: float) -> void:
	for drape in _drapes:
		drape.opened = opened
		drape.freed = freed


func joint(title: StringName) -> Transform3D:
	if not _moves.joints.names.has(title):
		return super(title)
	return global_transform * _body.transform * _moves.joints.place_of(_shown as JointPose, title)


## The middle between the jaws, however far they are open.
func mouth() -> Vector3:
	if lips == Vector3.ZERO:
		return super()
	return (_carried_by(JointTree.HEAD, lips) + _carried_by(JointTree.JAW, lips)) / 2.0


## Where a point of the modelled body is now that moves along with a joint.
func _carried_by(title: StringName, at: Vector3) -> Vector3:
	return joint(title) * (_moves.joints.place_of(_moves.joints.rest(), title).affine_inverse() * at)


## Where the whole skeleton would be if it had moved along with one joint.
func _carried_from_rest(title: StringName) -> Transform3D:
	return joint(title) * _moves.joints.place_in_skeleton(_moves.joints.rest(), title).affine_inverse()


## Faces throw none: they are inside the shadow of the hair, and have many triangles.
func _throw_shadow(shape: MeshInstance3D) -> void:
	if _is_face(shape):
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		ShadowShape.stand_in(shape, _title(shape))


static func _is_face(shape: MeshInstance3D) -> bool:
	return shape.get_blend_shape_count() > 0


func _title(shape: MeshInstance3D) -> String:
	return "%s_%s" % [model.resource_path.get_file().get_basename(), shape.name]


func _drape_over(skeleton: Skeleton3D) -> void:
	var layers: Dictionary[StringName, SculptedDrape] = {}
	for fabric in drapes:
		layers[fabric.title] = SculptedDrape.new(skeleton, fabric, _look.bulk, layers.get(fabric.over))
		skeleton.add_child(layers[fabric.title])
	_drapes.assign(layers.values())


## The titles of all whose joints move by themselves.
func _swinging() -> PackedStringArray:
	return PackedStringArray(cloth.map(_title_of) + drapes.map(_title_of))


static func _title_of(fabric: Resource) -> StringName:
	return fabric.get(&"title")


func _find(animation: StringName) -> Clip:
	if animation == DEFEAT and _carriage.reeled > 0.5 and _moves.has(DEFEAT_LYING):
		return _moves.find(DEFEAT_LYING)
	return _moves.find(_shell.name_of(animation, _moves) if _shell else animation)


func _idle(delta: float) -> Pose:
	var velocity := _inertia.velocity / (_look.size * _growth)
	_sidling.advance(_carriage.course, _carriage.treads(), delta)
	return _bearing.pose(Vector2(velocity.x, velocity.z).length(), delta)


func _show(pose: Pose, offset: Vector3, delta: float) -> void:
	_pose_skeleton(_give.applied(_sidling.turned(pose as JointPose), _inertia))
	_body.position = offset
	_grip.advance(delta)
	_sway.advance(delta)
	if _face:
		var expression := _expression()
		var pulls_face := not expression.is_empty() and expression == _asked
		_face.advance(delta, expression, _material.eyes_closed() and not pulls_face)


func _expression() -> StringName:
	if _defeated:
		return FaceShapes.CALM
	if _carriage.reeling:
		return FaceShapes.SURPRISED
	if _asked:
		return _asked
	return FaceShapes.DETERMINED if _clip else FaceShapes.CALM


func _sweeps_at(clip: Clip, beat: float) -> Array[Sweep]:
	var parts := _striking(clip as SculptedClip)
	if parts.size() > 1:
		parts = _foremost(parts, clip.sample(beat) as JointPose)
	var sweeps: Array[Sweep] = []
	for part in parts:
		sweeps.append(_sweep_of(part, parts[part], clip as SculptedClip, beat))
	return sweeps


## The joints that may land a blow, and how far along each the part that hits is.
func _striking(clip: SculptedClip) -> Dictionary[StringName, float]:
	if not strikers.is_empty():
		return strikers
	if _look.weapon == FigureDefinition.Weapon.CLAWS:
		return {JointTree.ITEM_R: 0.0, JointTree.ITEM_L: 0.0}
	if clip.left_blows:
		return {JointTree.ITEM_L: 0.0}
	return {JointTree.ITEM_R: SweepFinder.LENGTHS.get(_look.weapon, 0.0)}


## Of several that can strike, the one in front, and those side by side with it.
func _foremost(parts: Dictionary[StringName, float], pose: JointPose) -> Dictionary[StringName, float]:
	var ahead: Dictionary[StringName, float] = {}
	for part in parts:
		ahead[part] = (_moves.joints.place_of(pose, part) * Vector3(0, parts[part], 0)).z
	var result: Dictionary[StringName, float] = {}
	for part in parts:
		if ahead[part] < ahead.values().min() + SweepFinder.TOGETHER:
			result[part] = parts[part]
	return result


func _sweep_of(part: StringName, reach: float, clip: SculptedClip, beat: float) -> Sweep:
	var around := AROUND / clip.length
	var tips: PackedVector3Array = [] # seen from the chest
	for step in STEPS * 2 + 1:
		var pose := clip.sample(beat + around * (float(step) / STEPS - 1.0)) as JointPose
		var tip := _moves.joints.place_of(pose, part) * Vector3(0, reach, 0)
		tips.append(tip - _moves.joints.place_of(pose, JointTree.TORSO) * HEART)
	var sweep := SweepPath.read(tips)
	if strikers.has(part): # a beast's chest is not where that of somebody upright is
		sweep.from = _body.transform * (_moves.joints.place_of(clip.sample(beat), JointTree.TORSO) * HEART)
	return sweep


func _pose_skeleton(pose: JointPose) -> void:
	var joints := _moves.joints
	_skeleton.set_bone_pose_position(joints.bones[joints.number_of(JointTree.HIPS)], pose.hips)
	for joint in joints.bones.size():
		_skeleton.set_bone_pose_rotation(joints.bones[joint], pose.turns[joint])
	for joint in _away:
		if not pose.away.has(joint):
			_skeleton.set_bone_pose_position(joints.bones[joint], joints.offset_of(joints.names[joint]))
	_away.assign(pose.away.keys())
	for joint in _away:
		_skeleton.set_bone_pose_position(joints.bones[joint], pose.away[joint])
