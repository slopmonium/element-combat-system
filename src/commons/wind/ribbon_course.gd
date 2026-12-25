class_name RibbonCourse
## Where the Ribbon Run leads, seen from above: pairs of poles, from the middle of the downs to
## the rim, and the gust that comes after whoever starts.

const LAND := Emblem.Id.SWIFT
## Across and out.
const GATES: Array[Vector2] = [Vector2(30, 112), Vector2(41, 123), Vector2(29, 135), Vector2(42, 146), Vector2(30, 158), Vector2(42, 170), Vector2(34, 184)]
## Between the two poles of a pair.
const WIDE := 5.4
## How fast the gust follows, and how many metres after the runner it starts.
const SPEED := 7.4
const HEAD_START := 9.0


static func gate(index: int) -> Vector2:
	return CommonsPlan.spot(LAND, GATES[index].x, GATES[index].y)


## Which way one runs through a pair of poles.
static func ahead(index: int) -> Vector2:
	return (gate(mini(index + 1, GATES.size() - 1)) - gate(maxi(index - 1, 0))).normalized()


## The left and the right pole.
static func poles(index: int) -> Array[Vector2]:
	var aside := ahead(index).orthogonal() * WIDE / 2.0
	return [gate(index) + aside, gate(index) - aside]


## Whether someone gets through a pair of poles in the right direction on the way from one place
## to another.
static func leads_through(index: int, from: Vector2, to: Vector2) -> bool:
	var way := ahead(index)
	var before := (from - gate(index)).dot(way)
	var after := (to - gate(index)).dot(way)
	if before >= 0.0 or after < 0.0:
		return false
	var at := from.lerp(to, before / (before - after)) - gate(index)
	return absf(at.dot(way.orthogonal())) < WIDE / 2.0


static func length() -> float:
	return distance_to_gate(GATES.size() - 1)


static func distance_to_gate(index: int) -> float:
	var result := 0.0
	for next in range(1, index + 1):
		result += gate(next - 1).distance_to(gate(next))
	return result


## How far along the course someone is who has come through [param passed] last.
static func progress(passed: int, at: Vector2) -> float:
	if passed >= GATES.size() - 1:
		return length()
	var way := gate(passed + 1) - gate(passed)
	return distance_to_gate(passed) + clampf((at - gate(passed)).dot(way.normalized()), 0.0, way.length())


## A place that far along, also a little before its start.
static func place(along: float) -> Vector2:
	for next in range(1, GATES.size()):
		var from := gate(next - 1)
		var long := from.distance_to(gate(next))
		if along <= long or next == GATES.size() - 1:
			return from + (gate(next) - from) / long * along
		along -= long
	return Vector2.ZERO
