class_name FieldOfView
## Whether somebody can see a thing, going by which way they look. What stands in between does
## not count.

## Things count as seen a little beyond the picture's edges, so that nobody catches them at it.
const MARGIN := deg_to_rad(5.0)


## Whether any of [param points] is in the picture of [param camera].
static func meets(camera: Camera3D, points: PackedVector3Array) -> bool:
	var size := camera.get_viewport().get_visible_rect().size
	return is_met(camera.global_transform, camera.fov, size.x / maxf(size.y, 1.0), points)


## [param view] is the camera's height of view in degrees, [param wide] its picture's width as
## a share of its height.
static func is_met(eye: Transform3D, view: float, wide: float, points: PackedVector3Array) -> bool:
	var up := tan(minf(deg_to_rad(view) / 2.0 + MARGIN, 1.5))
	var aside := tan(minf(atan(tan(deg_to_rad(view) / 2.0) * wide) + MARGIN, 1.5))
	var to_eye := eye.affine_inverse()
	for point in points:
		var seen := to_eye * point
		if seen.z < 0.0 and absf(seen.x) < -seen.z * aside and absf(seen.y) < -seen.z * up:
			return true
	return false
