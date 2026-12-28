class_name RootsPlan
## Measurements of the Roots: a square hall, and three wings that each lead out in two rooms' width
## and come back, so that whoever finishes one is in the hall again. All rooms are drawn on tiles.
## How high walls and doors are is up to each wing, and where its rooms are to [WingLayout].

const TILE := 2.0
const WALL := 0.5
const WALL_HIGH := 7.0
## The doors of a wing are this far from the middle of their side of the hall.
const DOORS := 9.5
## Half the hall, and how far from its middle the rooms begin.
const HALL := 15.0
const WINGS_FROM := 20.0
const WINGS := 3
const ROOMS := 6

## The four sides of a room. FAR leads away from the hall.
enum Edge { FAR, RIGHT, NEAR, LEFT }

## The sides of each room, in their order, on which one comes in and leaves.
const WAYS_IN: Array[Edge] = [Edge.NEAR, Edge.NEAR, Edge.NEAR, Edge.LEFT, Edge.FAR, Edge.FAR]
const WAYS_OUT: Array[Edge] = [Edge.FAR, Edge.FAR, Edge.RIGHT, Edge.NEAR, Edge.NEAR, Edge.NEAR]
## The room that has a small one beside it, and on which side.
const SIDE_DOOR_OF := 3
const SIDE_DOOR := Edge.RIGHT


## The place of a wing, with -Z leading away from the hall. They lie east, north and west: one comes in from the south.
static func wing(index: int) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI / 2.0 * (index - 1)), Vector3.ZERO)


static func is_in_hall(at: Vector3) -> bool:
	return maxf(absf(at.x), absf(at.z)) < HALL


## Where the way into a wing leaves the hall, in the measures of the wing.
static func first_door() -> Vector3:
	return Vector3(-DOORS, 0, -WINGS_FROM)


## The way out of a room through one of its sides.
static func outward(side: Edge) -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, -PI / 2.0 * side)


## The same, as the step from one tile to the next.
static func step(side: Edge) -> Vector2i:
	return [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT][side]
