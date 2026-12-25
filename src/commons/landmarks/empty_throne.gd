class_name EmptyThrone
extends CommonsStonework
## The landmark of the Crown's land: a throne for somebody twenty metres tall, up a stair whose
## steps grow. Nobody sits on it. Whatever tore away one arm and a corner of the back left a
## way up to its top, from where one sees the whole island.

const LAND := Emblem.Id.CROWN
## Beside the middle of the land, or the stones of the court would hide who once sat here.
const ACROSS := -5.0
const OUT := 146.0
## How much higher every step is than the one before, and where its front edge lies.
const RISES: Array[float] = [0.35, 0.55, 0.75, 0.95, 1.15, 1.35, 1.55, 1.7, 1.85]
const FRONTS: Array[float] = [18.6, 17.1, 15.6, 14.1, 10.0, 8.5, 7.0, 5.5, 4.0]
const WIDEST := 22.0
const NARROWEST := 14.4
## The step on which his feet stood.
const FOOTREST := 3
const SEAT := 10.2
const BASE := 5.0
const ARM := Vector3(2.2, 5.4, 7.6)
const ARM_ACROSS := 6.1
const BACK := Vector3(13.2, 15.0, 2.2)
const BACK_AT := -5.1
## Where the back is still whole, and how high each piece is that is left beside that.
const WHOLE := 1.5
const BROKEN: Array[float] = [13.45, 11.85, 10.2, 8.6, 7.0]
const HEMP := Color("b59a78")


## A place on the throne: across, above the lowest step's foot, and toward the court.
static func spot(at: Vector3) -> Vector3:
	var seen := CommonsPlan.spot(LAND, ACROSS + at.x, OUT - at.z)
	return Vector3(seen.x, _foot() + at.y, seen.y)


## The ways to its top, step by step.
static func way_up() -> Array[Vector3]:
	var ways: Array[Vector3] = [spot(Vector3(0, 0, FRONTS[0] + 2.0))]
	var high := 0.0
	for step in RISES.size():
		high += RISES[step]
		ways.append(spot(Vector3(0, high, FRONTS[step] - 0.75)))
	ways.append(spot(Vector3(2.0, SEAT, 0.4)))
	ways.append(spot(Vector3(3.4, SEAT + 1.75, 0.4)))
	ways.append(spot(Vector3(4.4, SEAT + 3.55, 0.4)))
	ways.append(spot(Vector3(ARM_ACROSS, SEAT + ARM.y, 0.0)))
	ways.append(spot(Vector3(ARM_ACROSS, SEAT + ARM.y, -3.2)))
	for piece in range(BROKEN.size() - 1, -1, -1):
		ways.append(spot(Vector3(_piece_across(piece), SEAT + BROKEN[piece], BACK_AT + 0.4)))
	ways.append(spot(Vector3(0.4, SEAT + BACK.y, BACK_AT + 0.5)))
	ways.append(spot(Vector3(-3.0, SEAT + BACK.y, BACK_AT + 0.5)))
	return ways


## The ground in front of the stair.
static func _foot() -> float:
	return CommonsRelief.height(CommonsPlan.spot(LAND, ACROSS, OUT - FRONTS[0] - 1.0))


static func _piece_across(piece: int) -> float:
	return WHOLE + (piece + 0.5) * _piece_wide()


static func _piece_wide() -> float:
	return (BACK.x / 2.0 - WHOLE) / BROKEN.size()


func _mossiness() -> float:
	return 0.25


func _raise(m: Masonry) -> void:
	var ahead := Emblem.direction(LAND)
	m.at(spot(Vector3.ZERO), rad_to_deg(atan2(-ahead.x, -ahead.y)), func() -> void:
		_stair(m)
		m.at(Vector3.UP * SEAT, 0.0, func() -> void:
			_seat(m)
			_back(m)
			_rubble(m)))
	RoyalStone.chips(m, LAND, OUT - 24.0, CommonsPlan.RING + 4.0, 23)


func _stair(m: Masonry) -> void:
	var high := 0.0
	for step in RISES.size():
		high += RISES[step]
		var wide := lerpf(WIDEST, NARROWEST, step / (RISES.size() - 1.0))
		var behind: float = FRONTS[step + 1] - 0.3 if step + 1 < FRONTS.size() else BACK_AT - 1.1
		var deep := FRONTS[step] - behind
		# The lower steps go all around, each a little less.
		m.block(Vector3(wide, high + BASE, deep), RoyalStone.BODY if step % 2 == 0 else RoyalStone.BODY.lerp(RoyalStone.ROBE, 0.35), Vector3(0, (high - BASE) / 2.0, FRONTS[step] - deep / 2.0))
		m.trim(Vector3(wide + 0.16, 0.16, 0.3), RoyalStone.ROBE, Vector3(0, high - 0.1, FRONTS[step] - 0.08))
		if step == FOOTREST:
			_footprints(m, high)
	# Flanks, as thick as the arms above them.
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(1.5, SEAT - 1.6 + BASE, 9.4), RoyalStone.ROBE, Vector3(side * (NARROWEST / 2.0 + 0.7), (SEAT - 1.6 - BASE) / 2.0, -1.5))
		m.trim(Vector3(1.8, 0.35, 9.7), RoyalStone.GOLD, Vector3(side * (NARROWEST / 2.0 + 0.7), SEAT - 1.6, -1.5))


## Where he stood for so long, the stone is worn.
func _footprints(m: Masonry, high: float) -> void:
	for side: float in [-1.0, 1.0]:
		m.at(Vector3(side * 2.4, high, FRONTS[FOOTREST] - 2.2), side * 5.0, func() -> void:
			m.shape(PartMesh.new().cone(0.95, 0.95, 0.05, RoyalStone.ROBE.darkened(0.25), Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 1.75))))


func _seat(m: Masonry) -> void:
	m.trim(Vector3(9.4, 0.1, 6.6), RoyalStone.ROBE, Vector3(0, 0.03, -0.4))
	m.trim(Vector3(7.6, 0.1, 5.2), Color("7c4a5e"), Vector3(0, 0.07, -0.4))
	_arm(m, -1.0, ARM.z)
	# He took the front of this one along.
	_arm(m, 1.0, ARM.z - 2.6)
	for bit in 5:
		Boulder.raise(m, Vector3(ARM_ACROSS + (bit - 2) * 0.42, 0.7 + 2.1 * fmod(bit * 0.618, 1.0), 1.3), Vector3(0.9, 1.5, 0.8), bit, RoyalStone.BODY)
	_rope(m)


func _arm(m: Masonry, side: float, long: float) -> void:
	var middle := -4.0 + long / 2.0
	m.block(Vector3(ARM.x, ARM.y, long), RoyalStone.BODY, Vector3(side * ARM_ACROSS, ARM.y / 2.0, middle))
	m.trim(Vector3(ARM.x + 0.36, 0.5, long + 0.1), RoyalStone.ROBE, Vector3(side * ARM_ACROSS, ARM.y - 0.35, middle))
	m.trim(Vector3(ARM.x + 0.2, 0.22, long + 0.06), RoyalStone.GOLD, Vector3(side * ARM_ACROSS, 0.9, middle))
	if side < 0.0:
		m.shape(PartMesh.new().ball(1.15, RoyalStone.GOLD, Vector3(side * ARM_ACROSS, ARM.y - 0.3, 3.7)))
		RoyalStone.seal(m, 0.75, Transform3D(Basis.IDENTITY, Vector3(side * ARM_ACROSS, 2.6, 3.62)))


func _back(m: Masonry) -> void:
	var left := -BACK.x / 2.0
	var wide := WHOLE - left
	m.block(Vector3(wide, BACK.y, BACK.z), RoyalStone.BODY, Vector3(left + wide / 2.0, BACK.y / 2.0, BACK_AT))
	for piece in BROKEN.size():
		var high := BROKEN[piece]
		m.block(Vector3(_piece_wide() + 0.02, high, BACK.z - 0.1 * (piece % 2)), RoyalStone.BODY.lerp(RoyalStone.ROBE, 0.12 * (piece % 3)), Vector3(_piece_across(piece), high / 2.0, BACK_AT))
	# What a king sees when he turns around.
	m.trim(Vector3(7.0, 8.4, 0.2), RoyalStone.ROBE, Vector3(-0.9, 5.9, BACK_AT + 1.12))
	RoyalStone.seal(m, 2.3, Transform3D(Basis.IDENTITY, Vector3(-0.9, 7.2, BACK_AT + 1.3)))
	m.trim(Vector3(0.7, BACK.y - 0.3, 0.3), RoyalStone.GOLD, Vector3(left + 0.7, BACK.y / 2.0, BACK_AT + 1.12))
	m.trim(Vector3(wide + 0.3, 0.6, BACK.z + 0.4), RoyalStone.ROBE, Vector3(left + wide / 2.0, BACK.y - 0.75, BACK_AT))
	# Three points stood on it. The third is gone.
	for across: float in [-4.9, -0.9]:
		RoyalStone.throne_crest(m, Transform3D(Basis.IDENTITY, Vector3(across, BACK.y - 0.05, BACK_AT - 0.75)))


## What broke off and stayed. It makes a way up.
func _rubble(m: Masonry) -> void:
	m.block(Vector3(1.7, 2.6, 2.4), RoyalStone.BODY, Vector3(3.5, 0.45, 0.4), Vector3(0, 9, 0))
	m.block(Vector3(1.3, 4.0, 2.2), RoyalStone.BODY.lerp(RoyalStone.ROBE, 0.3), Vector3(4.45, 1.55, 0.4), Vector3(0, -4, 0))
	for stone in 7:
		Boulder.raise(m, Vector3(1.6 + stone * 0.55, 0.15, 2.1 + 0.9 * sin(stone * 2.3)), Vector3.ONE * (0.4 + 0.35 * fmod(stone * 0.618, 1.0)), stone + 20, RoyalStone.BODY)


## Somebody had to climb up here to tie it.
func _rope(m: Masonry) -> void:
	var half := Vector2(ARM.x / 2.0 + 0.12, ARM.y / 2.0)
	for turn in 2:
		var along := 1.3 + turn * 0.24
		var at := Vector3(-ARM_ACROSS, ARM.y / 2.0, along)
		m.shape(PartMesh.new().sweep([at + Vector3(-half.x, half.y + 0.1, 0), at + Vector3(half.x, half.y + 0.1, 0), at + Vector3(half.x, -half.y + 0.1, 0.1)], [0.09, 0.09, 0.09], HEMP, Vector3.BACK, 1.0, 5))
	m.shape(PartMesh.new().sweep([Vector3(-4.85, 0.12, 1.4), Vector3(-3.6, 0.1, 2.4), Vector3(-2.2, 0.1, 2.0), Vector3(-1.4, 0.12, 3.6), Vector3(-1.2, -0.05, 4.12), Vector3(-1.1, -1.3, 4.14)], [0.09, 0.09, 0.09, 0.09, 0.09, 0.13], HEMP, Vector3.UP, 1.0, 5))
