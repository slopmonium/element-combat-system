class_name CommonsPlan
## Measurements of the Commons: the court on its rise in the middle, and around it one land
## for each emblem, which lies where that emblem's side of the court faces.

const RADIUS := 200.0
const DEPTH := 110.0
const SEED := 14
## Its outline strays from a circle by at most a tenth.
const RAGGEDNESS := 0.45
const COLUMNS := 180

## The court stands this high, on level ground of this radius, and the slope ends further out.
const RISE := 14.0
const TOP := 28.0
const FOOT := 64.0
## The ring road that joins the lands, before the ridges between them begin.
const RING := 69.0

static var _shape: IslandShape


static func shape() -> IslandShape:
	if _shape == null:
		_shape = IslandShape.new(RADIUS, DEPTH, SEED)
		_shape.raggedness = RAGGEDNESS
		_shape.columns = COLUMNS
	return _shape


## A place in a land, seen from above: how far to the right of its middle, looking out from
## the court, and how far out.
static func spot(land: Emblem.Id, across: float, out: float) -> Vector2:
	var ahead := Emblem.direction(land)
	return ahead * out + ahead.orthogonal() * -across


## How far a place is across and out, in the land's own measures.
static func within(land: Emblem.Id, at: Vector2) -> Vector2:
	var ahead := Emblem.direction(land)
	return Vector2(at.dot(-ahead.orthogonal()), at.dot(ahead))


## The land a place belongs to. The very middle has to belong to one as well.
static func land_at(at: Vector2) -> Emblem.Id:
	return Emblem.Id.CROWN if at.is_zero_approx() else Emblem.nearest(at)
