class_name AvenueOfLaws
extends CommonsStonework
## Two rows of pillars with one law on each. The further one walks, the pettier they get. The
## last is blank.

const LAND := Emblem.Id.CROWN
const ACROSS := -32.0
const FROM := 85.0
const BETWEEN := 7.6
## How far a pillar is from the middle of the way.
const ASIDE := 3.1
const PILLAR := Vector3(1.25, 4.4, 1.25)
const REACH := 3.0
const INK := Color("5d4a55")
const LAWS: Array[String] = [
	"Nobody stands above the law.",
	"Nobody takes what is not theirs.",
	"Whoever gives their word keeps it.",
	"The king makes the law.",
	"Whoever speaks to the king kneels.",
	"Whoever speaks about the king stands.",
	"What lies on a road belongs to the road. The roads belong to the king.",
	"Ropes longer than a man is tall are handed in at the gate.",
	"Nobody steps on the king's shadow. In the evening it is long.",
	"Birds do not sit on the king.",
	"Nobody counts the laws.",
]
const NUMERALS: Array[String] = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", ""]


func _ready() -> void:
	super()
	for number in NUMERALS.size():
		var words := LAWS[number] if number < LAWS.size() else "There is nothing on this one yet. A chisel lies in front of it."
		var inscription := Inscription.new(words, REACH)
		var at := _place(number)
		at.x -= signf(at.x - ACROSS) * 1.3
		inscription.position = on_ground(CommonsPlan.spot(LAND, at.x, at.y), 1.2)
		add_child(inscription)


## Across and out. The odd ones stand on the left.
static func _place(number: int) -> Vector2:
	return Vector2(ACROSS + (ASIDE if number % 2 == 1 else -ASIDE), FROM + (number / 2) * BETWEEN)


func _mossiness() -> float:
	return 0.35


func _raise(m: Masonry) -> void:
	for number in NUMERALS.size():
		var at := _place(number)
		at_spot(m, LAND, at.x, at.y, func() -> void:
			m.at(Vector3.ZERO, -90.0 if at.x > ACROSS else 90.0, _pillar.bind(m, number)))
	for slab in 11:
		var out := FROM - 1.0 + slab * 3.9
		at_spot(m, LAND, ACROSS + sin(slab * 2.1) * 0.3, out, func() -> void:
			m.trim(Vector3(1.9, 0.4, 2.7), WorldMaterial.PALE.lerp(WorldMaterial.WORN, fmod(slab * 0.618, 1.0)), Vector3(0, -0.13, 0), Vector3(0, sin(slab * 1.7) * 8.0, 0)))


## Its front is +Z.
func _pillar(m: Masonry, number: int) -> void:
	var tone := RoyalStone.BODY.lerp(WorldMaterial.PALE, fmod(number * 0.382, 1.0) * 0.5)
	m.block(Vector3(PILLAR.x + 0.5, 1.4, PILLAR.z + 0.5), RoyalStone.ROBE, Vector3(0, -0.35, 0))
	m.block(Vector3(PILLAR.x, PILLAR.y + 1.0, PILLAR.z), tone, Vector3(0, PILLAR.y / 2.0 - 0.5, 0))
	m.trim(Vector3(PILLAR.x + 0.36, 0.34, PILLAR.z + 0.36), RoyalStone.ROBE, Vector3(0, PILLAR.y, 0))
	if number < LAWS.size():
		m.shape(PartMesh.new().ball(0.42, RoyalStone.GOLD, Vector3(0, PILLAR.y + 0.5, 0)))
		_carving(m, number)
	else:
		_tools(m)


## The number, and below it as many lines as the law needs.
func _carving(m: Masonry, number: int) -> void:
	var front := PILLAR.z / 2.0 + 0.012
	m.shape(BrushWriting.paint(NUMERALS[number], 0.36, RoyalStone.GOLD.darkened(0.25), number), Transform3D(Basis.IDENTITY, Vector3(0, 3.3, front)))
	m.up_close(func() -> void:
		for line in ceili(LAWS[number].length() / 13.0):
			m.trim(Vector3(0.62 + 0.26 * fmod((line + number) * 0.618, 1.0), 0.075, 0.02), INK, Vector3(0, 2.75 - line * 0.2, front)))


func _tools(m: Masonry) -> void:
	m.up_close(func() -> void:
		m.shape(PartMesh.new().sweep([Vector3(-0.35, 0.4, 0.75), Vector3(0.0, 0.42, 0.82), Vector3(0.12, 0.42, 0.85)], [0.035, 0.035, 0.01], Timber.IRON, Vector3.UP, 1.0, 6))
		Timber.pole(m, Vector3(0.2, 0.42, 0.7), Vector3(0.62, 0.42, 0.9), 0.04, Timber.PALE)
		m.trim(Vector3(0.14, 0.16, 0.3), Timber.IRON, Vector3(0.64, 0.44, 0.91), Vector3(0, -25, 0))
		for chip in 5:
			Boulder.raise(m, Vector3(-0.5 + chip * 0.24, 0.08, 1.05 + 0.2 * sin(chip * 2.0)), Vector3.ONE * 0.16, chip, RoyalStone.BODY))
