class_name LineupFraming
## Places a lens so that a row of figures stands where the interface leaves room for it. The
## lens looks level, along -Z, and the middle of the row stands at the origin.


## Where the lens has to be. [param feet] is where the feet of the first and of the last figure
## belong on the screen, as shares of its size. They stand [param span] metres apart.
static func lens_position(feet: PackedVector2Array, span: float, aspect: float, fov: float) -> Vector3:
	var metres_wide := span / maxf(feet[-1].x - feet[0].x, 0.01)
	var metres_high := metres_wide / aspect
	var middle := (feet[0] + feet[-1]) / 2.0
	return Vector3(
		(0.5 - middle.x) * metres_wide,
		(middle.y - 0.5) * metres_high,
		metres_high / 2.0 / tan(deg_to_rad(fov) / 2.0)
	)
