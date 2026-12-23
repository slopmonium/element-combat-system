class_name Emblem
## The six ideologies and the geometry of the wheel they sit on.

enum Id { NONE = -1, CROWN, CRADLE, FANG, TORCH, SWIFT, VEIL }

const COUNT := 6
const ALL: Array[Id] = [Id.CROWN, Id.CRADLE, Id.FANG, Id.TORCH, Id.SWIFT, Id.VEIL]
const OPPOSITE_DISTANCE := 3


## Steps around the wheel, 0 to 3. Asking about NONE gives 0.
static func distance(a: Id, b: Id) -> int:
	if a == Id.NONE or b == Id.NONE:
		return 0
	var steps := absi(a - b)
	return mini(steps, COUNT - steps)


static func opposite(emblem: Id) -> Id:
	if emblem == Id.NONE:
		return Id.NONE
	return ((emblem + OPPOSITE_DISTANCE) % COUNT) as Id


## Unit vector from the centre of the wheel, Crown at the top, clockwise, y down.
static func direction(emblem: Id) -> Vector2:
	if emblem == Id.NONE:
		return Vector2.ZERO
	return Vector2.from_angle(-PI / 2.0 + emblem * TAU / COUNT)


static func nearest(point: Vector2) -> Id:
	if point.is_zero_approx():
		return Id.NONE
	var best := Id.NONE
	var best_alignment := -INF
	for emblem in ALL:
		var alignment := point.dot(direction(emblem))
		if alignment > best_alignment:
			best_alignment = alignment
			best = emblem
	return best
