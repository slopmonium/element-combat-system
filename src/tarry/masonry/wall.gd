class_name Wall
## A straight wall with openings for doors and windows.


## Stands on [param low], from one point to another, seen from above. Each of
## [param openings] is how far along the wall it begins, how high above its foot, and its size.
static func raise(m: Masonry, from: Vector2, to: Vector2, low: float, high: float, thick: float, color: Color, openings: Array[Rect2] = []) -> void:
	var length := from.distance_to(to)
	var turn := rad_to_deg(atan2(from.y - to.y, to.x - from.x))
	m.at(Vector3(from.x, low, from.y), turn, func() -> void:
		var along := 0.0
		for opening in openings:
			_piece(m, along, opening.position.x, 0.0, high, thick, color)
			_piece(m, opening.position.x, opening.end.x, 0.0, opening.position.y, thick, color)
			_piece(m, opening.position.x, opening.end.x, opening.end.y, high, thick, color)
			_frame(m, opening, thick)
			along = opening.end.x
		_piece(m, along, length, 0.0, high, thick, color))


static func _piece(m: Masonry, from: float, to: float, low: float, high: float, thick: float, color: Color) -> void:
	if to - from > 0.01 and high - low > 0.01:
		m.block(Vector3(to - from, high - low, thick), color, Vector3((from + to) / 2.0, (low + high) / 2.0, 0))


static func _frame(m: Masonry, opening: Rect2, thick: float) -> void:
	const BEAM := 0.16
	var middle := opening.get_center()
	for side: float in [opening.position.x, opening.end.x]:
		m.trim(Vector3(BEAM, opening.size.y + BEAM, thick + 0.1), TarryPaint.TIMBER, Vector3(side, middle.y, 0))
	m.trim(Vector3(opening.size.x + BEAM, BEAM, thick + 0.12), TarryPaint.TIMBER, Vector3(middle.x, opening.end.y, 0))
	if opening.position.y > 0.1:
		m.trim(Vector3(opening.size.x + BEAM, BEAM, thick + 0.12), TarryPaint.TIMBER, Vector3(middle.x, opening.position.y, 0))
