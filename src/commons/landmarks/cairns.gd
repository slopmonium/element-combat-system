class_name Cairns
extends CommonsStonework
## Small piles of stones beside the way through a pass, each left by somebody. Whoever comes by
## can lay one more on a pile. It stays there as long as the team stays on the island.

## A stone was laid here.
signal laid(at: Vector3)

const LAND := Emblem.Id.SWIFT
const PILES := 240
## How far from the middle of the pass they stand, along the ridge and across it.
const BESIDE_WAY := Vector2(1.9, 7.0)
const REACH := 19.0
const STEEPEST := 0.7
const APART := 0.62
## Piles that wait for a stone, along the ridge and beside it. One after the other.
const YOURS: Array[Vector2] = [Vector2(2.6, 3.4), Vector2(-2.7, -1.0), Vector2(2.5, -5.2)]
const MOST := 8
const TONES: Array[Color] = [Color("c9b6a6"), Color("a8958f"), Color("8c7b86"), Color("bba79d"), Color("97908f")]

var _offer := Usable.new()
var _stones := 0


func _ready() -> void:
	super()
	_offer.prompt = "Add a stone"
	_offer.reach = 2.3
	_offer.used.connect(lay_stone)
	add_child(_offer)
	_wait_at(0)


## How many the team has laid.
func count() -> int:
	return _stones


func lay_stone() -> void:
	var pile := _stones / MOST
	var number := _stones % MOST
	var stone := MeshInstance3D.new()
	stone.mesh = _mesh(_stones)
	stone.material_override = WorldMaterial.stone(0.0)
	stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stone)
	var rests := _place_of(pile) + Vector3.UP * _height_of(number + 2)
	stone.position = rests + Vector3.UP * 0.35
	stone.rotation.y = _stones * 2.4
	var fall := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(stone, "position:y", rests.y, 0.16)
	fall.tween_callback(laid.emit.bind(rests))
	_stones += 1
	if _stones == MOST * YOURS.size():
		_offer.available = false
	else:
		_wait_at(_stones / MOST)


func _wait_at(pile: int) -> void:
	_offer.position = _place_of(pile) + Vector3.UP * 0.8


static func _place_of(pile: int) -> Vector3:
	return _spot(YOURS[pile].x, YOURS[pile].y)


## Beside the middle of the pass: along the ridge, and to the Veil's side of it.
static func _spot(along: float, beside: float) -> Vector3:
	return on_ground(Ridge.spot(LAND, Ridge.PASS + along, beside))


func _mossiness() -> float:
	return 0.2


func _raise(m: Masonry) -> void:
	for pile in YOURS.size():
		m.at(_place_of(pile), pile * 50.0, func() -> void:
			m.shape(_pebble(0.62, 0.16, pile, TONES[1]), Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 0)))
			_pile(m, 2, 1.0, pile + 500))
	var chance := RandomNumberGenerator.new()
	chance.seed = 9
	var taken: Array[Vector3] = []
	for pile in YOURS.size():
		taken.append(_place_of(pile))
	for attempt in PILES * 6:
		if taken.size() == PILES:
			break
		var along := (1.0 if chance.randf() < 0.5 else -1.0) * lerpf(BESIDE_WAY.x, BESIDE_WAY.y, pow(chance.randf(), 1.5))
		var at := _spot(along, chance.randfn(0.0, 0.42) * REACH)
		var size := chance.randf_range(0.6, 1.5)
		if CommonsRelief.slope(Vector2(at.x, at.z)) > STEEPEST or taken.any(func(other: Vector3) -> bool: return other.distance_to(at) < APART):
			continue
		taken.append(at)
		var work := func() -> void: m.at(at, chance.randf() * 360.0, _pile.bind(m, chance.randi_range(2, 5) if size < 1.15 else chance.randi_range(5, 9), size, taken.size()))
		if size > 1.15:
			work.call()
		else:
			m.up_close(work)


static func _pile(m: Masonry, stones: int, size: float, seed: int) -> void:
	for stone in stones:
		var wide := _width_of(stone) * size
		m.shape(_pebble(wide, _thickness_of(stone) * size, seed * 7 + stone, TONES[(seed * 3 + stone * 2) % TONES.size()]), Transform3D(Basis(Vector3.UP, seed + stone * 1.7), Vector3(0.02 * sin(seed + stone * 2.0), _height_of(stone) * size, 0.02 * cos(seed * 1.3 + stone))))


static func _width_of(stone: int) -> float:
	return 0.36 * pow(0.87, stone)


static func _thickness_of(stone: int) -> float:
	return 0.135 * pow(0.92, stone)


## Where the middle of a stone in a pile is.
static func _height_of(stone: int) -> float:
	var high := 0.07
	for below in stone:
		high += (_thickness_of(below) + _thickness_of(below + 1)) * 0.5
	return high


static func _mesh(number: int) -> Mesh:
	var stone := number % MOST + 2
	return _pebble(_width_of(stone), _thickness_of(stone), number + 900, TONES[number % TONES.size()]).mesh()


## Flat and worn, this wide and high.
static func _pebble(wide: float, high: float, seed: int, tone: Color) -> PartMesh:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 6
	ball.rings = 3
	var pebble := PartMesh.new().add(ball, tone, Vector3.ZERO)
	for index in pebble.vertices.size():
		var way := pebble.vertices[index]
		var angle := atan2(way.z, way.x)
		var bulge := 1.0 + 0.16 * sin(angle * 2.0 + seed) + 0.08 * sin(angle * 3.0 + seed * 1.7)
		pebble.vertices[index] = Vector3(way.x * bulge * wide * 1.1, clampf(way.y * 1.5, -0.5, 0.5) * high, way.z * bulge * wide * 0.86)
	return pebble.faceted()
