extends TestCase

const TWO_HANDED: Array = [FigureDefinition.Weapon.GREATSWORD, FigureDefinition.Weapon.HAMMER, FigureDefinition.Weapon.SPEAR, FigureDefinition.Weapon.MAUL]


func test_a_limb_reaches_its_target_without_stretching() -> void:
	var root := Vector3(0.1, 1.4, 0.0)
	var end := Vector3(0.3, 1.2, -0.35)
	var bent := Limb.reach(root, end, 0.27, 0.30, Vector3(1, -1, 0), true)
	var elbow := root + bent[0] * Vector3.DOWN * 0.27
	check_near((elbow + bent[1] * Vector3.DOWN * 0.30).distance_to(end), 0.0, "hand is there")
	check(elbow.x > (root.x + end.x) / 2.0, "elbow points outward")


func test_a_limb_too_short_points_at_its_target() -> void:
	var bent := Limb.reach(Vector3.ZERO, Vector3(0, 0, -5), 0.3, 0.3, Vector3.DOWN, true)
	var hand := bent[0] * Vector3.DOWN * 0.3 + bent[1] * Vector3.DOWN * 0.3
	check_near(hand.length(), 0.6, "stretched out", 0.01)
	check(hand.normalized().dot(Vector3.FORWARD) > 0.99, "toward it")


func test_blows_of_a_clip_land_on_the_cues() -> void:
	var clip := PoseClip.new(FigurePose.new(), [[0.0, PoseClip.SOFT, {}], [1.0, PoseClip.SOFT, {}]], [0.3, 0.6])
	var cues: PackedFloat32Array = [0.5, 0.7]
	check_near(clip.progress(0.0, cues, 1.2), 0.0, "starts")
	check_near(clip.progress(0.5, cues, 1.2), 0.3, "first blow")
	check_near(clip.progress(0.7, cues, 1.2), 0.6, "second blow")
	check_near(clip.progress(1.2, cues, 1.2), 1.0, "ends")
	check_near(clip.progress(9.0, cues, 1.2), 1.0, "holds its end")


func test_mirroring_twice_changes_nothing() -> void:
	var changes := { FigurePose.CHEST: Vector3(-8, 32, 5), FigurePose.HAND_R: Vector3(0.3, 1.2, -0.4), FigurePose.FOOT_L: Vector3(-0.2, 0.08, 0.1), FigurePose.HOLD: Vector3(1, 0.2, 0) }
	var once := FigurePose.mirrored(changes)
	check_equal(once[FigurePose.HAND_L], Vector3(-0.3, 1.2, -0.4), "other hand, other side")
	check_equal(FigurePose.mirrored(once), changes, "back again")


func test_two_handed_weapons_stay_in_both_hands() -> void:
	for weapon in TWO_HANDED:
		_each_moment(weapon, func(rig: FigureRig, pose: FigurePose, moment: String) -> void:
			if pose.parts[FigurePose.HOLD].x < 1.0:
				return
			var weapon_at := rig.get_bone_global_pose(rig.bone_of(FigureRig.WEAPON))
			var left := rig.get_bone_global_pose(rig.bone_of(FigureRig.OFFHAND)).origin
			var away := (weapon_at.affine_inverse() * left) * Vector3(1, 1, 0) # the haft runs along Z
			check(away.length() < 0.03, "%s: left hand is %.2f m off the haft" % [moment, away.length()]))


func test_feet_stay_out_of_the_ground() -> void:
	_each_moment(FigureDefinition.Weapon.GREATSWORD, func(rig: FigureRig, _pose: FigurePose, moment: String) -> void:
		for foot: StringName in [FigureRig.FOOT_L, FigureRig.FOOT_R]:
			var height := rig.get_bone_global_pose(rig.bone_of(foot)).origin.y
			check(height > 0.0, "%s: ankle at %.2f m" % [moment, height]))


## Calls [param look] with the rig, the pose and a name, all through every action.
func _each_moment(weapon: FigureDefinition.Weapon, look: Callable) -> void:
	var rig := FigureRig.new(FigureDefinition.new())
	var stance := PoseLibrary.stance_for(weapon)
	var solver := PoseSolver.new(rig, stance.fit)
	for animation in PoseLibrary.names():
		var clip := PoseLibrary.find(animation, weapon)
		for step in 21:
			var pose := clip.sample(step / 20.0)
			solver.apply(pose)
			look.call(rig, pose, "%s of weapon %d at %.2f" % [animation, weapon, step / 20.0])
	rig.free()
