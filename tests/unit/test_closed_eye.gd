extends TestCase
## When somebody sees a thing, and when the lid of the eye goes up.


func test_one_sees_what_is_in_the_picture() -> void:
	var ahead := PackedVector3Array([Vector3(0, 0, -10)])
	check(FieldOfView.is_met(Transform3D.IDENTITY, 60.0, 1.7, ahead), "ahead")
	check(not FieldOfView.is_met(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO), 60.0, 1.7, ahead), "not behind")
	check(not FieldOfView.is_met(Transform3D(Basis(Vector3.UP, deg_to_rad(60)), Vector3.ZERO), 60.0, 1.7, ahead), "nor far to the side")
	check(FieldOfView.is_met(Transform3D(Basis(Vector3.UP, deg_to_rad(47)), Vector3.ZERO), 60.0, 1.7, ahead), "just beyond the edge counts")
	check(not FieldOfView.is_met(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(47)), Vector3.ZERO), 60.0, 1.7, ahead), "the picture is less high than wide")
	check(FieldOfView.is_met(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO), 60.0, 1.7, [Vector3(0, 0, -10), Vector3(1, 0, 10)]), "one point is enough")


func test_the_lid_goes_up_once_nobody_looks() -> void:
	check(not ClosedEye.wants_open(false, true, false, false, false, false), "shut while it is seen")
	check(not ClosedEye.wants_open(false, false, false, false, false, false), "it waits a moment")
	check(ClosedEye.wants_open(false, false, true, false, false, false), "then it opens")
	check(ClosedEye.wants_open(true, false, true, false, false, false), "and stays open")
	check(not ClosedEye.wants_open(true, true, false, false, false, false), "until somebody looks")


func test_it_never_shuts_on_anybody() -> void:
	check(ClosedEye.wants_open(true, true, false, false, false, true), "somebody stands in its way")
	check(ClosedEye.wants_open(true, true, false, false, true, false), "the camera is still outside")
	check(ClosedEye.wants_open(true, true, false, true, false, false), "or still inside")
	check(not ClosedEye.wants_open(true, true, false, true, true, false), "both are in")


func test_the_opening_ends_at_its_corners() -> void:
	check_near(ClosedEye.edge(ClosedEye.HIGH, 0.0), ClosedEye.HIGH, "top")
	check_near(ClosedEye.edge(ClosedEye.LOW, 0.0), ClosedEye.LOW, "bottom")
	for side: float in [-1.0, 1.0]:
		for end: float in [ClosedEye.HIGH, ClosedEye.LOW]:
			check_near(ClosedEye.edge(end, side * ClosedEye.CORNER.x), ClosedEye.CORNER.y, "corner")
