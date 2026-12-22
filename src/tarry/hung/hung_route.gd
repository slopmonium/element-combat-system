class_name HungRoute
extends Node3D
## Everything that hangs over the square and can be stood on: the way up to the star, and the
## two ways out onto the wave.

## Lumps of ground: middle of the top, width and depth, how far they hang down.
const CLODS: Dictionary[String, Array] = {
	"first": [Vector3(-22, 18, -59), Vector2(9.5, 8.0), 4.6],
	"second": [Vector3(-27, 22, -46), Vector2(8.5, 6.5), 4.0],
	"orchard": [Vector3(4, 34, -22), Vector2(9.0, 8.0), 4.8],
	"ledge": [Vector3(13, 37, -27), Vector2(5.4, 4.6), 3.0],
	"shelf": [Vector3(18, 40, -33.5), Vector2(5.4, 5.0), 3.2],
	"high": [Vector3(14, 51.5, -63), Vector2(5.6, 5.4), 3.4],
	"higher": [Vector3(4.5, 54.2, -66.5), Vector2(5.4, 4.8), 3.0],
	"last": [Vector3(-5.5, 57, -63.5), Vector2(5.2, 4.6), 3.0],
}
## Stones in between: middle of the top, and width.
const STONES: Array[Vector4] = [
	Vector4(-16.0, 17.3, -64.4, 2.2),
	Vector4(-24.2, 19.5, -53.6, 2.0), Vector4(-26.6, 20.9, -51.0, 1.8),
	Vector4(-26.0, 23.7, -40.4, 2.2),
	Vector4(20.4, 43.0, -36.6, 2.2),
	Vector4(18.6, 49.4, -59.2, 2.2),
	# Out to the painter.
	Vector4(-27.4, 20.6, -62.6, 2.2), Vector4(-24.6, 23.2, -66.8, 2.0), Vector4(-21.0, 26.0, -70.0, 2.2), Vector4(-17.0, 28.8, -72.6, 2.0),
	# Down to the wave's other end.
	Vector4(29.6, 45.0, -57.4, 2.4), Vector4(33.0, 41.4, -62.0, 2.0), Vector4(35.4, 38.2, -66.2, 2.2),
	Vector4(9.4, 35.4, -25.0, 1.8),
	Vector4(-19.4, 28.9, -77.3, 2.4),
]


func _ready() -> void:
	var seed := 400
	for title in CLODS:
		var clod: Array = CLODS[title]
		seed += 1
		var shape := seed
		var piece := HungPiece.new("hung_" + title, func(m: Masonry) -> void:
			Clod.raise(m, clod[1], clod[2], shape)
			_garnish(m, title), TarryMaterial.built(), (clod[1] as Vector2).x / 2.0, 1.6)
		_hang(piece, clod[0])
	for index in STONES.size():
		var stone := STONES[index]
		var piece := HungPiece.new("stone_%d" % index, func(m: Masonry) -> void: Clod.raise(m, Vector2.ONE * stone.w, stone.w * 0.8, 500 + index, index % 3 != 0), TarryMaterial.built(), stone.w / 2.0, 1.0)
		_hang(piece, Vector3(stone.x, stone.y, stone.z))
	_hang(HungPiece.new("hung_house", HungHouse.raise, TarryMaterial.built(), 7.0, 3.0), Vector3(-23, 25, -31))
	_hang(HungPiece.new("hung_church", HungChurch.raise, TarryMaterial.built(), 8.5, 3.6), HungChurch.MIDDLE)


func _hang(piece: HungPiece, at: Vector3) -> void:
	piece.position = at
	add_child(piece)


## What was on that ground when it went.
static func _garnish(m: Masonry, title: String) -> void:
	match title:
		"first":
			Household.pew(m, Vector3(-1.6, 0, 1.2), 160.0)
			Household.lantern(m, Vector3(1.9, 1.72, -1.6), true, 1.1)
			m.block(Vector3(0.12, 1.9, 0.12), TarryPaint.TIMBER, Vector3(2.2, 0.9, -1.6))
			m.trim(Vector3(0.5, 0.08, 0.08), TarryPaint.TIMBER, Vector3(2.0, 1.76, -1.6))
		"second":
			_cart(m, Vector3(-1.0, 0, 0.4))
		"orchard":
			StillTree.new(3, 4.6).raise(m, Vector3(1.6, 0, -0.8))
			for apple in 9:
				m.shape(PartMesh.new().ball(0.09, TarryPaint.ACCENTS[0].lightened(0.15), Vector3(1.6 + sin(apple * 2.4) * 1.5, 1.2 + apple * 0.13, -0.8 + cos(apple * 2.4) * 1.5)))
		"shelf":
			for post in 4:
				m.trim(Vector3(0.12, 0.9, 0.12), TarryPaint.TIMBER, Vector3(-1.8 + post * 1.1, 0.4, 1.7 - post * 0.12), Vector3(0, 0, post * 5 - 8))
		"last":
			Household.lantern(m, Vector3(-1.2, 1.7, -1.0), true, 1.1)
			m.block(Vector3(0.12, 1.9, 0.12), TarryPaint.TIMBER, Vector3(-1.5, 0.9, -1.0))
			m.trim(Vector3(0.5, 0.08, 0.08), TarryPaint.TIMBER, Vector3(-1.3, 1.76, -1.0))


static func _cart(m: Masonry, at: Vector3) -> void:
	m.within(Transform3D(Basis.from_euler(Vector3(0.12, 0.5, 0.16)), at), func() -> void:
		m.block(Vector3(1.5, 0.12, 2.6), TarryPaint.WOOD, Vector3(0, 0.75, 0))
		for side: float in [-1.0, 1.0]:
			m.trim(Vector3(0.08, 0.5, 2.6), TarryPaint.WOOD, Vector3(side * 0.75, 1.0, 0))
			m.shape(PartMesh.new().cone(0.62, 0.62, 0.1, TarryPaint.OLD_WOOD, Vector3(side * 0.95, 0.62, 0.3), Vector3(0, 0, 90)).cone(0.12, 0.12, 0.16, TarryPaint.IRON, Vector3(side * 0.98, 0.62, 0.3), Vector3(0, 0, 90)))
		for sack in 3:
			m.shape(PartMesh.new().ball(0.36, TarryPaint.LINEN.darkened(0.15), Vector3(-0.3 + sack * 0.32, 1.05, -0.7 + sack * 0.6), Vector3(1, 0.8, 1.2))))
