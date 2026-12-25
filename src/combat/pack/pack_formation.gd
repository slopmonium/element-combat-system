class_name PackFormation
## Where the animals of a pack belong: around whoever called them, around their prey, or beside
## whoever leads them. All of it is on the level of the one in the middle.

const GATHERED := 2.2
const GATHERING_PACE := 3.1 ## radians a second
const RING := 2.6
const RING_PACE := 1.5
## Beside the leader, in metres to the right and ahead. They keep to the sides and ahead, out of the way
## of the player's camera.
const BESIDE: Array[Vector2] = [Vector2(-1.8, 0.9), Vector2(2.0, 0.6), Vector2(-3.1, -0.1), Vector2(3.2, -0.3), Vector2(-1.2, 2.8), Vector2(1.5, 3.1)]
## How far they keep from each other and from their prey while they run.
const ELBOW_ROOM := 1.2
## How far those who stroll stray from there.
const STRAYING := 0.7


## Evenly spread around [param middle], and running around it.
static func gathered(middle: Vector3, index: int, size: int, seconds: float) -> Vector3:
	return middle + _around(TAU * index / size + seconds * GATHERING_PACE, GATHERED)


## Around the prey, each at a distance of its own.
static func circling(prey: Combatant, index: int, size: int, seconds: float) -> Vector3:
	var turning := RING_PACE if index % 3 else -RING_PACE
	return prey.position + _around(TAU * index / size + seconds * turning, prey.radius + RING + 0.45 * sin(index * 2.1))


## Beside a leader who looks along [param ahead].
static func beside(leader: Vector3, ahead: Vector3, index: int, seconds: float) -> Vector3:
	var spot := BESIDE[index % BESIDE.size()] * (1.0 + index / BESIDE.size() * 0.5)
	spot += Vector2(sin(seconds * 0.55 + index * 1.7), cos(seconds * 0.43 + index * 2.3)) * STRAYING
	return leader + ahead.cross(Vector3.UP) * spot.x + ahead * spot.y


## A way out for whoever is too close to something of the given [param size].
static func apart(away: Vector3, size: float) -> Vector3:
	var flat := Vector3(away.x, 0, away.z)
	var gap := flat.length() - size
	return flat.normalized() * (ELBOW_ROOM - gap) * 2.0 if gap < ELBOW_ROOM else Vector3.ZERO


static func _around(angle: float, far: float) -> Vector3:
	return Vector3(sin(angle), 0, cos(angle)) * far
