class_name ReadingCamp
extends CampSite
## A great book on a round table of stone, for those who read it standing. Candles, shelves and
## piles of books stand around it.

const TABLE := 0.86
const HIGH := 0.93
const WORDS := "On the page they are at it says: Somebody stands behind you."


func _ready() -> void:
	super()
	var inscription := Inscription.new(WORDS, 2.7)
	inscription.position = low(Vector2.ZERO) + Vector3.UP * 1.1
	add_child(inscription)


func _raise(m: Masonry) -> void:
	super(m)
	m.at(low(Vector2.ZERO), 0.0, _table.bind(m))
	for slab in 12:
		var angle := TAU * slab / 12.0
		m.at(low(Vector2.from_angle(angle) * 3.3) + Vector3.DOWN * 0.13, -rad_to_deg(angle), func() -> void:
			m.trim(Vector3(1.5, 0.4, 1.62), WorldMaterial.PALE.lerp(ClosedEye.SKIN_EDGE, 0.25 + 0.5 * fmod(slab * 0.618, 1.0)), Vector3.ZERO))
	for shelf: Vector3 in [Vector3(-5.6, -2.6, 62), Vector3(-5.9, 1.9, 104), Vector3(5.5, -3.0, -58)]:
		m.at(low(Vector2(shelf.x, shelf.y)), shelf.z, _shelf.bind(m, int(shelf.z)))
	for stack: Vector3 in [Vector3(-3.9, -4.4, 6), Vector3(3.9, 4.6, 7), Vector3(5.6, 1.4, 5), Vector3(-4.6, 4.0, 4), Vector3(4.7, 3.7, 4)]:
		Books.pile(m, low(Vector2(stack.x, stack.y)), int(stack.z), int(stack.x * 7.0) + 40)
	for candle: Vector3 in [Vector3(-3.4, -4.9, 0.5), Vector3(4.6, 4.9, 0.4), Vector3(5.9, 0.7, 0.55), Vector3(-5.2, 3.6, 0.35)]:
		Candle.stand(m, low(Vector2(candle.x, candle.y)), candle.z)


func _table(m: Masonry) -> void:
	m.body(PartMesh.new().cone(0.42, 0.62, HIGH + 0.4, ClosedEye.SKIN_EDGE, Vector3(0, HIGH / 2.0 - 0.2, 0)))
	m.body(PartMesh.new().cone(TABLE, TABLE * 0.8, 0.16, WorldMaterial.PALE, Vector3(0, HIGH - 0.08, 0)))
	m.at(Vector3(0, HIGH, 0), 0.0, func() -> void: Books.open(m, Vector2(0.62, 0.86), 0.09, 5))
	for candle in 4:
		var way := Vector2.from_angle(TAU * (candle + 0.5) / 4.0) * TABLE * 0.86
		Candle.stand(m, Vector3(way.x, HIGH, way.y), 0.16 + 0.05 * (candle % 3), 0.045)


## Two metres wide. Its books look toward +Z.
func _shelf(m: Masonry, seed: int) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	m.block(Vector3(2.1, 2.7, 0.08), Timber.WOOD, Vector3(0, 1.05, -0.22))
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(0.1, 2.7, 0.52), Timber.WOOD, Vector3(side * 1.05, 1.05, 0))
	for board in 4:
		var high := 0.12 + board * 0.72
		m.trim(Vector3(2.1, 0.07, 0.5), Timber.PALE, Vector3(0, high, 0))
		if board == 3:
			break
		var at := -0.96
		while at < 0.86:
			var thick := chance.randf_range(0.07, 0.15)
			var tall := chance.randf_range(0.38, 0.58)
			if chance.randf() > 0.16:
				m.trim(Vector3(thick, tall, 0.34), Books.COVERS[chance.randi() % Books.COVERS.size()], Vector3(at + thick / 2.0, high + 0.035 + tall / 2.0, 0.02), Vector3(0, 0, -9 if chance.randf() < 0.12 else 0))
			at += thick + 0.012


func _fire_size() -> float:
	return 0.8


func _fire_place() -> Vector2:
	return Vector2(3.0, -5.0)
