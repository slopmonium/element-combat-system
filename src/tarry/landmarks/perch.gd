class_name Perch
extends Landmark
## Boards and beams around the star's lower half. One arrives from the north and has to walk
## round to the side that looks down on the town.

const INNER := TownPlan.STAR_RADIUS + 0.35
const OUTER := TownPlan.STAR_RADIUS + 4.0
const SIDES := 30


## Built around the star's middle axis, with its floor at zero.
func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 58
	var width := OUTER - INNER
	for side in SIDES:
		var degrees := side * 360.0 / SIDES
		var wide := TAU * OUTER / SIDES
		m.at(Vector3.ZERO, -degrees, func() -> void:
			for board in 3:
				m.trim(Vector3(width + chance.randf_range(-0.2, 0.25), 0.1, wide / 3.0 - 0.04), TarryPaint.BOARD.darkened(chance.randf() * 0.25), Vector3(INNER + width / 2.0, -0.05, (board - 1) * wide / 3.0))
			m.bar(Vector3(width, 0.3, wide + 0.15), Vector3(INNER + width / 2.0, -0.15, 0))
			m.trim(Vector3(width + 0.4, 0.22, 0.22), TarryPaint.TIMBER, Vector3(INNER + width / 2.0, -0.22, wide / 2.0))
			m.trim(Vector3(0.18, 0.2, wide + 0.1), TarryPaint.TIMBER, Vector3(OUTER - 0.3, -0.2, 0))
			m.trim(Vector3(0.14, 3.6, 0.14), TarryPaint.TIMBER, Vector3(OUTER - 1.6, -1.6, wide / 2.0), Vector3(0, 0, 58))
			# A rail all around, but for the way in and the lift.
			var is_open := absf(angle_difference(deg_to_rad(degrees), deg_to_rad(-90))) < 0.24 or absf(angle_difference(deg_to_rad(degrees), deg_to_rad(38))) < 0.12
			if not is_open:
				m.block(Vector3(0.12, 1.05, 0.12), TarryPaint.TIMBER, Vector3(OUTER - 0.12, 0.5, wide / 2.0))
				m.block(Vector3(0.1, 0.1, wide + 0.1), TarryPaint.TIMBER, Vector3(OUTER - 0.12, 0.98, 0)))
	for index in 6:
		var way := Vector2.from_angle(deg_to_rad(200.0 + index * 24.0)) * (OUTER - 0.8)
		if index % 2 == 0:
			Household.crate(m, Vector3(way.x, 0, way.y), 0.7 + 0.1 * index / 2.0, index * 25.0)
		else:
			Household.barrel(m, Vector3(way.x, 0, way.y), 0.9)
	_seat(m)
	_chains(m)


## Somebody's chair, with its back to the star, looking at the town.
func _seat(m: Masonry) -> void:
	Household.chair(m, Vector3(1.9, 0, OUTER - 1.3), 180.0, TarryPaint.LINNET_BLUE, 0.86)
	m.trim(Vector3(0.6, 0.05, 0.5), TarryPaint.ACCENTS[3], Vector3(2.7, 0.03, OUTER - 1.2), Vector3(0, 20, 0))


## The ring holds on to what hangs near it.
func _chains(m: Masonry) -> void:
	var inverse := global_transform.affine_inverse()
	Household.rope(m, Vector3(-OUTER + 3.0, -0.2, -9.6), inverse * (HungRoute.CLODS["last"][0] + Vector3(1.0, -0.6, 1.0)), 0.09)
	Household.rope(m, Vector3(OUTER - 1.4, -0.2, -3.0), inverse * (HungChurch.MIDDLE + Vector3(-5.6, 4.6, 2.0)), 0.09, 0.8, 6)
	Household.rope(m, Vector3(OUTER - 2.6, -0.2, 7.4), inverse * (HungRoute.CLODS["shelf"][0] + Vector3(-1.0, 0.2, 0)), 0.09, 0.8, 6)
