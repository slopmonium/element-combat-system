class_name RootsPlan
## Measurements of the Roots: a square hall, and three wings that each lead out in two rooms' width
## and come back, so that whoever finishes one is in the hall again. All rooms are drawn on tiles.

const TILE := 2.0
## Tiles along each side of a room, and of the small one beside it.
const SIDE := 9
const SMALL_SIDE := 5
const ROOM := TILE * SIDE
const WALL := 0.5
const PITCH := ROOM + WALL * 2.0
const WALL_HIGH := 7.0
const DOOR_WIDE := 4.0
const DOOR_HIGH := 4.0
## Half the hall, and how far from its middle the rooms begin.
const HALL := 15.0
const WINGS_FROM := 20.0
const WINGS := 3
const ROOMS := 6

## The four sides of a room. FAR leads away from the hall.
enum Edge { FAR, RIGHT, NEAR, LEFT }

## Where the rooms are, in their order: which column, and how many rooms from the hall.
const PLACES: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(1, 1), Vector2i(1, 0)]
const WAYS_IN: Array[Edge] = [Edge.NEAR, Edge.NEAR, Edge.NEAR, Edge.LEFT, Edge.FAR, Edge.FAR]
const WAYS_OUT: Array[Edge] = [Edge.FAR, Edge.FAR, Edge.RIGHT, Edge.NEAR, Edge.NEAR, Edge.NEAR]
## The room that has a small one beside it, and on which side.
const SIDE_DOOR_OF := 3
const SIDE_DOOR := Edge.RIGHT


## The place of a wing, with -Z leading away from the hall. They lie east, north and west: one comes in from the south.
static func wing(index: int) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI / 2.0 * (index - 1)), Vector3.ZERO)


## The middle of a room, in the measures of its wing.
static func room(index: int) -> Vector3:
	var place := PLACES[index]
	return Vector3((place.x - 0.5) * PITCH, 0, -(WINGS_FROM + PITCH * (place.y + 0.5)))


static func small_room() -> Vector3:
	return room(SIDE_DOOR_OF) + Vector3(ROOM / 2.0 + WALL * 2.0 + TILE * SMALL_SIDE / 2.0, 0, 0)


## The way out of a room through one of its sides.
static func outward(side: Edge) -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, -PI / 2.0 * side)
