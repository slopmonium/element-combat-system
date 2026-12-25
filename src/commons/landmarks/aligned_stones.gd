class_name AlignedStones
extends CommonsStonework
## Seven stones that lean and stand anyhow, with scratches on them that mean nothing. Seen from
## one place they stand side by side, and the scratches are words.
##
## The words are painted on a picture that stands upright between the stones, and thrown from
## there onto each of them, away from the eye of whoever stands in the right place.

const LAND := Emblem.Id.VEIL
## Where one has to stand, and what one has to look at, across and out.
const SPOT := Vector2(39.5, 103.0)
const PICTURE := Vector2(27.5, 113.5)
const WORDS := "IT LOOKS\nWHEN YOU\nDO NOT"
const LETTER := 1.0
## The middle of the words, over the ground at the picture.
const MIDDLE := 3.75
## Where the player's camera is when it looks there: behind them, and over the ground.
const BEHIND := 5.2
const EYE := 2.5
## Where one stone ends in the picture and the next one begins.
const EDGES: Array[float] = [-3.35, -2.3, -1.5, -0.42, 0.42, 1.55, 2.35, 3.35]
## How far away each stone is, compared to the picture, and how it is turned and leans, in degrees.
const DISTANCES: Array[float] = [1.12, 0.84, 1.24, 0.95, 0.76, 1.17, 0.90]
const TURNS: Array[float] = [36.0, -42.0, -30.0, 47.0, -36.0, 28.0, -46.0]
const LEANS: Array[float] = [6.0, -9.0, 10.0, -5.0, 8.0, -11.0, 7.0]
const TOPS: Array[Vector2] = [Vector2(2.35, 2.75), Vector2(2.95, 2.5), Vector2(2.6, 3.1), Vector2(3.25, 2.8), Vector2(2.55, 2.95), Vector2(3.05, 2.6), Vector2(2.75, 2.3)]
const DEEP := -5.8
## How much further from the eye a stone's back is than its front.
const THICK := 1.055
const SCRATCH := Color("43375a", 0.0)
const UP_CLOSE := "Scratches, as deep as a finger. They go nowhere."


func _ready() -> void:
	super()
	for stone in DISTANCES.size():
		var inscription := Inscription.new(UP_CLOSE, 2.2)
		inscription.position = _thrown(stone, Vector2((EDGES[stone] + EDGES[stone + 1]) / 2.0, -2.6))
		add_child(inscription)


## From where the words can be read.
static func eye() -> Vector3:
	var ahead := (_seen_from_above(PICTURE) - _seen_from_above(SPOT)).normalized()
	return on_ground(_seen_from_above(SPOT)) + Vector3(-ahead.x * BEHIND, EYE, -ahead.y * BEHIND)


## The picture, with +X to the right and +Z toward the eye.
static func picture() -> Transform3D:
	var at := on_ground(_seen_from_above(PICTURE), MIDDLE)
	var toward := (eye() - at) * Vector3(1, 0, 1)
	return Transform3D(Basis(Vector3.UP, atan2(toward.x, toward.z)), at)


static func _seen_from_above(at: Vector2) -> Vector2:
	return CommonsPlan.spot(LAND, at.x, at.y)


## Where a point of the picture ends up on a stone.
static func _thrown(stone: int, at: Vector2) -> Vector3:
	var from := eye()
	return from + (picture() * Vector3(at.x, at.y, 0) - from) * _share(stone, at)


## How far away the stone is there, compared to the picture.
static func _share(stone: int, at: Vector2) -> float:
	var from := eye()
	var middle := picture() * Vector3((EDGES[stone] + EDGES[stone + 1]) / 2.0, 0, 0)
	var way := picture() * Vector3(at.x, at.y, 0) - from
	return (from + (middle - from) * DISTANCES[stone] - from).dot(_front(stone)) / way.dot(_front(stone))


## Where the scratched side of a stone looks.
static func _front(stone: int) -> Vector3:
	return picture().basis * (Basis(Vector3.UP, deg_to_rad(TURNS[stone])) * Basis(Vector3.RIGHT, deg_to_rad(LEANS[stone]))).z


func _mossiness() -> float:
	return 0.6


func _raise(m: Masonry) -> void:
	var words := BrushWriting.paint(WORDS, LETTER, SCRATCH, 6)
	for stone in DISTANCES.size():
		m.body(_stone(stone))
		m.shape(_scratches(stone, words))
	_standing_place(m)


## It fills its share of the picture, seen from the eye, and hides nothing beside it.
static func _stone(stone: int) -> PartMesh:
	var left := EDGES[stone]
	var right := EDGES[stone + 1]
	var tops := TOPS[stone]
	var notch := (right - left) * 0.24
	var outline: PackedVector2Array = [Vector2(left, DEEP), Vector2(left, tops.x - 0.25), Vector2(left + notch, tops.x), Vector2(right - notch, tops.y), Vector2(right, tops.y - 0.35), Vector2(right, DEEP)]
	var from := eye()
	var front: PackedVector3Array = []
	var back: PackedVector3Array = []
	for corner in outline:
		front.append(_thrown(stone, corner))
		back.append(from + (front[-1] - from) * THICK)
	var tone := WorldMaterial.WORN.lerp(ClosedEye.SKIN_EDGE, 0.2 + 0.5 * fmod(stone * 0.618, 1.0))
	var part := PartMesh.new()
	for corner in range(1, outline.size() - 1):
		_face(part, [front[0], front[corner], front[corner + 1]], tone)
		_face(part, [back[0], back[corner + 1], back[corner]], tone)
	for corner in outline.size():
		var next := (corner + 1) % outline.size()
		_face(part, [front[corner], back[corner], back[next]], tone)
		_face(part, [front[corner], back[next], front[next]], tone)
	return part


static func _face(part: PartMesh, corners: PackedVector3Array, tone: Color) -> void:
	var normal := (corners[2] - corners[0]).cross(corners[1] - corners[0]).normalized()
	for corner in corners:
		part.indices.append(part.vertices.size())
		part.vertices.append(corner)
		part.normals.append(normal)
		part.colors.append(tone)


## What a stone catches of the words.
static func _scratches(stone: int, words: PartMesh) -> PartMesh:
	const SLIT := 0.02
	var strip: PackedVector2Array = [Vector2(EDGES[stone] + SLIT, -9), Vector2(EDGES[stone + 1] - SLIT, -9), Vector2(EDGES[stone + 1] - SLIT, 9), Vector2(EDGES[stone] + SLIT, 9)]
	var part := PartMesh.new()
	for dab in range(0, words.vertices.size(), 4):
		var outline: PackedVector2Array = []
		for corner in 4:
			outline.append(Vector2(words.vertices[dab + corner].x, words.vertices[dab + corner].y))
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(outline, strip):
			var corners := Geometry2D.triangulate_polygon(piece)
			for index in range(0, corners.size(), 3):
				var thrown: PackedVector3Array = []
				for corner in 3:
					thrown.append(_thrown(stone, piece[corners[index + corner]]) + _front(stone) * 0.018)
				if (thrown[2] - thrown[0]).cross(thrown[1] - thrown[0]).dot(_front(stone)) < 0.0:
					thrown = [thrown[0], thrown[2], thrown[1]]
				_face(part, thrown, SCRATCH)
	return part


## A flat stone that many have stood on.
func _standing_place(m: Masonry) -> void:
	var ahead := (_seen_from_above(PICTURE) - _seen_from_above(SPOT)).normalized()
	var place := Transform3D(Basis(Vector3.UP, atan2(-ahead.x, -ahead.y)), on_ground(_seen_from_above(SPOT)))
	m.within(place, func() -> void:
		m.body(PartMesh.new().cone(0.95, 1.05, 0.5, Color(WorldMaterial.PALE, 0.0), Vector3(0, -0.12, 0)))
		for side: float in [-1.0, 1.0]:
			m.within(Transform3D(Basis.IDENTITY, Vector3(side * 0.17, 0.135, 0)), Footprint.lay.bind(m, side > 0.0)))
