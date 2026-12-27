extends TestCase
## Whoever walks another way than they look puts their feet where they really go.

const PICTURE := 1.0 / 60.0
const SPEED := 1.6
## Seconds until it has turned its hips, and then two of walking.
const SETTLING := 1.0
const WATCHED := 2.0


func test_feet_do_not_slide_whichever_way_they_walk() -> void:
	for definition in _walkers():
		var ahead := _sliding(definition, 0.0)
		for degrees: float in [45, 90, -90, 150, 180]:
			var sliding := _sliding(definition, deg_to_rad(degrees))
			check(sliding < ahead + 0.35, "%s at %d degrees slides at %.2f m/s, straight ahead at %.2f" % [definition.display_name, degrees, sliding, ahead])


func test_they_keep_looking_ahead() -> void:
	for definition in _walkers():
		var visual := _visual_of(definition)
		var moves := visual.moves()
		var sidling := Sidling.new(moves.joints, visual.planted())
		visual.free()
		for picture in 60:
			sidling.advance(PI / 2, true, PICTURE)
		var pose := moves.find(&"walk").sample(0.0)
		var turned := sidling.turned(pose)
		check(_turn(moves, pose, turned, JointTree.HIPS) > 40.0, "%s turns the hips" % definition.display_name)
		check(_turn(moves, pose, turned, JointTree.HEAD) < 10.0, "and the head hardly")
		for picture in 60:
			sidling.advance(0.0, false, PICTURE)
		check(_turn(moves, pose, sidling.turned(pose), JointTree.HIPS) < 1.5, "and back once it stands")


func test_steps_change_without_a_jump() -> void:
	for definition in _walkers():
		var visual := _visual_of(definition)
		var moves := visual.moves()
		var limbs := visual.planted()
		visual.free()
		var carriage := Carriage.new()
		var sidling := Sidling.new(moves.joints, limbs)
		var bearing := SculptedBearing.new(moves, carriage, sidling)
		carriage.is_walking = true
		var before := {}
		var fastest := 0.0
		for picture in 240:
			var course: float = [0.0, PI / 2, -PI / 2, PI][picture / 60]
			carriage.advance(PICTURE)
			sidling.advance(course, true, PICTURE)
			var pose := sidling.turned(bearing.pose(SPEED, PICTURE))
			for limb: Array in limbs:
				var place := moves.joints.place_of(pose, limb[2]).origin
				if picture > 20:
					fastest = maxf(fastest, place.distance_to(before[limb[2]]) / PICTURE)
				before[limb[2]] = place
		check(fastest < 12.0, "%s: a foot moves at %.1f m/s" % [definition.display_name, fastest])


func test_only_a_slow_turner_looks_elsewhere_while_it_turns() -> void:
	var body := CharacterBody3D.new()
	var motor := ActorMotor.new()
	motor.body = body
	body.add_child(motor)
	tree.root.add_child(body)
	motor.walk = Vector3.LEFT
	motor.face(Vector3.LEFT)
	check(is_zero_approx(motor.course()), "somebody nimble goes where they look")
	motor.turn_speed = 1.0
	check(is_equal_approx(motor.course(), PI / 2), "a slow one goes to the left for now")
	motor.turn_speed = ActorMotor.TURN_SPEED
	motor.face(Vector3.FORWARD)
	check(is_equal_approx(motor.course(), PI / 2), "whoever circles looks at somebody else")
	body.free()


## How fast the feet that stand move over the ground, on average, in metres a second.
func _sliding(definition: ActorDefinition, course: float) -> float:
	var visual := _visual_of(definition)
	var moves := visual.moves()
	var limbs := visual.planted()
	visual.free()
	var carriage := Carriage.new()
	var sidling := Sidling.new(moves.joints, limbs)
	var bearing := SculptedBearing.new(moves, carriage, sidling)
	carriage.is_walking = true
	var travel := Vector3.FORWARD.rotated(Vector3.UP, course) * SPEED * PICTURE
	var before := {}
	var total := 0.0
	var count := 0
	for picture in int((SETTLING + WATCHED) / PICTURE):
		carriage.advance(PICTURE)
		sidling.advance(course, true, PICTURE)
		var pose := sidling.turned(bearing.pose(SPEED, PICTURE))
		var tips := {}
		for limb: Array in limbs:
			tips[limb[2]] = moves.joints.place_of(pose, limb[2]).origin
		if picture * PICTURE > SETTLING:
			var lowest: StringName = tips.keys()[0]
			for foot: StringName in tips:
				if tips[foot].y < tips[lowest].y:
					lowest = foot
			total += ((tips[lowest] - before[lowest] + travel) * Vector3(1, 0, 1)).length() / PICTURE
			count += 1
		before = tips
	return total / count


## How far a joint is turned between two poses, in degrees.
func _turn(moves: SculptedMoves, from: JointPose, to: JointPose, joint: StringName) -> float:
	return rad_to_deg(moves.joints.place_of(from, joint).basis.get_rotation_quaternion().angle_to(moves.joints.place_of(to, joint).basis.get_rotation_quaternion()))


## All that walk on the ground.
func _walkers() -> Array[ActorDefinition]:
	return Cast.everyone().filter(func(definition: ActorDefinition) -> bool:
		if definition.visual == null:
			return false
		var visual := _visual_of(definition)
		var walks := not visual.planted().is_empty()
		visual.free()
		return walks)


func _visual_of(definition: ActorDefinition) -> SculptedVisual:
	return definition.visual.instantiate()
