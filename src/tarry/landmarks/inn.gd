class_name Inn
extends Landmark
## The inn, laid for a celebration. Behind the counter, steps lead down to the cellar and
## further on.

const SIZE := Vector2(14, 11)
const HIGH := 3.4
const CELLAR := 4.6
const WALL := 0.3


## Its front looks toward +X, to the square. The cellar steps lie along the back wall.
func _raise(m: Masonry) -> void:
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	var chance := RandomNumberGenerator.new()
	chance.seed = 14
	var plaster := TarryPaint.PLASTER[2]
	_floor(m, w, d)
	Wall.raise(m, Vector2(w, d), Vector2(w, -d), 0.1, HIGH, WALL, plaster, [Rect2(1.2, 0.9, 1.5, 1.4), Rect2(4.4, 0.0, 2.2, 2.6), Rect2(8.3, 0.9, 1.5, 1.4)])
	Wall.raise(m, Vector2(-w, -d), Vector2(-w, d), 0.1, HIGH, WALL, plaster)
	Wall.raise(m, Vector2(w, -d), Vector2(-w, -d), 0.1, HIGH, WALL, plaster, [Rect2(2.0, 0.9, 1.4, 1.4), Rect2(6.0, 0.9, 1.4, 1.4)])
	Wall.raise(m, Vector2(-w, d), Vector2(w, d), 0.1, HIGH, WALL, plaster, [Rect2(6.0, 0.9, 1.4, 1.4), Rect2(10.0, 0.9, 1.4, 1.4)])
	m.block(Vector3(SIZE.x + 0.5, 0.3, SIZE.y + 0.5), TarryPaint.TIMBER, Vector3(0, HIGH + 0.25, 0))
	m.block(Vector3(SIZE.x + 0.7, 2.6, SIZE.y + 0.7), plaster, Vector3(0, HIGH + 1.7, 0))
	_upper_windows(m, w, d, chance)
	SlateRoof.new(SIZE.x + 0.7, SIZE.y + 0.7, 0.88, TarryPaint.SLATE[1], plaster).raise(m, HIGH + 3.0, chance)
	for side: float in [-w * 0.3, w * 0.62]:
		m.block(Vector3(1.0, 2.6, 1.0), TarryPaint.STONE, Vector3(side, HIGH + 8.0, -1.6))
	_sign(m, Vector3(w + 0.2, 3.3, -2.6))
	_taproom(m, chance)
	_cellar(m)
	_dress(m, w, d)


## The front as guests should see it: flowers, somewhere to sit, and ivy at the corners.
func _dress(m: Masonry, w: float, d: float) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 41
	var trimmings := CottageTrimmings.new(26)
	trimmings.eaves(m, SIZE.x + 0.7, SIZE.y + 0.7, HIGH + 3.0, 0.88)
	m.at(Vector3.ZERO, -90.0, func() -> void:
		for along: float in [-3.55, 3.55]:
			trimmings.flower_box(m, Vector3(along, 0.92, -w - 0.27), 1.5, 1.0)
		for along: float in [-3.5, 3.5]:
			trimmings.flower_box(m, Vector3(along, HIGH + 1.06, -w - 0.5), 1.1, 1.0)
		for post: float in [-5.3, -1.95, 1.95, 5.3]:
			m.trim(Vector3(0.24, HIGH, 0.14), TarryPaint.TIMBER, Vector3(post, HIGH / 2.0, -w - 0.14))
			var inward := signf(3.6 - absf(post)) * signf(post)
			m.trim(Vector3(0.16, 1.1, 0.1), TarryPaint.TIMBER, Vector3(post + inward * 0.38, HIGH - 0.42, -w - 0.13), Vector3(0, 0, -inward * 45.0))
		m.block(Vector3(1.9, 0.1, 0.44), TarryPaint.WOOD, Vector3(2.4, 0.5, -w - 0.7))
		for leg: float in [-0.75, 0.75]:
			m.trim(Vector3(0.1, 0.46, 0.38), TarryPaint.TIMBER, Vector3(2.4 + leg, 0.24, -w - 0.7)))
	Household.barrel(m, Vector3(w + 0.7, 0.03, -2.0), 1.1)
	Household.barrel(m, Vector3(w + 0.75, 0.03, -4.9), 1.0)
	Ivy.climb(m, Vector3(w + 0.16, 0.0, d - 0.5), Vector3.BACK, Vector3.RIGHT, Vector2(1.7, 3.1), chance)
	Ivy.climb(m, Vector3(w - 2.2, 0.0, d + 0.16), Vector3.RIGHT, Vector3.BACK, Vector2(3.6, 3.1), chance)
	Ivy.climb(m, Vector3(-3.6, 0.0, -d - 0.16), Vector3.RIGHT, Vector3.FORWARD, Vector2(2.8, 3.1), chance, true)
	Shrub.grow(m, Vector3(w + 0.8, 0.0, d + 0.4), 0.65, chance)


## Whole, but for the hole over the steps.
func _floor(m: Masonry, w: float, d: float) -> void:
	_apron(m, w, d)
	var hole := Rect2(-w + 0.4, -d + 1.4, 1.9, 7.4)
	var tone := TarryPaint.BOARD.darkened(0.2)
	m.block(Vector3(w - hole.end.x, 0.3, SIZE.y), tone, Vector3((hole.end.x + w) / 2.0, -0.04, 0))
	m.block(Vector3(hole.end.x + w, 0.3, hole.position.y + d), tone, Vector3((hole.end.x - w) / 2.0, -0.04, (hole.position.y - d) / 2.0))
	m.block(Vector3(hole.end.x + w, 0.3, d - hole.end.y), tone, Vector3((hole.end.x - w) / 2.0, -0.04, (hole.end.y + d) / 2.0))
	m.block(Vector3(0.1, 0.9, 6.2), TarryPaint.TIMBER, Vector3(hole.end.x + 0.05, 0.55, hole.position.y + 3.1))


## Slabs around the house, where the square's paving ends.
func _apron(m: Masonry, w: float, d: float) -> void:
	const WIDE := 3.0
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(SIZE.x + WIDE * 2.0, 0.3, WIDE), TarryPaint.STONE, Vector3(0, -0.12, side * (d + WIDE / 2.0)))
		m.block(Vector3(WIDE, 0.3, SIZE.y), TarryPaint.STONE, Vector3(side * (w + WIDE / 2.0), -0.12, 0))


func _upper_windows(m: Masonry, w: float, d: float, chance: RandomNumberGenerator) -> void:
	for side in 4:
		var length := SIZE.x if side % 2 else SIZE.y
		var away := (d if side % 2 else w) + 0.36
		m.at(Vector3.ZERO, 90.0 * side - 90.0, func() -> void:
			var count := 4 if side % 2 else 3
			for index in count:
				var x := (index + 0.5) * length / count - length / 2.0
				m.trim(Vector3(1.1, 1.3, 0.14), TarryPaint.TIMBER, Vector3(x, HIGH + 1.8, -away))
				if chance.randf() < 0.7:
					m.light(Vector3(0.86, 1.06, 0.1), TarryPaint.WINDOW_LIGHT.lerp(TarryPaint.FAINT_LIGHT, chance.randf()), Vector3(x, HIGH + 1.8, -away - 0.05))
				else:
					m.trim(Vector3(0.86, 1.06, 0.1), TarryPaint.DARK_GLASS, Vector3(x, HIGH + 1.8, -away - 0.05))
				m.trim(Vector3(0.07, 1.06, 0.06), TarryPaint.TIMBER, Vector3(x, HIGH + 1.8, -away - 0.1))
			for beam in count + 1:
				m.trim(Vector3(0.2, 2.6, 0.1), TarryPaint.TIMBER, Vector3(beam * length / count - length / 2.0, HIGH + 1.7, -away)))


func _sign(m: Masonry, at: Vector3) -> void:
	m.trim(Vector3(1.6, 0.1, 0.1), TarryPaint.IRON, at + Vector3(0.7, 0.5, 0))
	m.trim(Vector3(1.0, 0.8, 0.08), TarryPaint.BOARD, at + Vector3(0.9, -0.1, 0), Vector3(0, 0, 0))
	m.trim(Vector3(0.3, 0.42, 0.12), TarryPaint.BRASS, at + Vector3(0.9, -0.12, 0))
	m.trim(Vector3(0.3, 0.08, 0.13), TarryPaint.LINEN, at + Vector3(0.9, 0.1, 0))


func _taproom(m: Masonry, chance: RandomNumberGenerator) -> void:
	# The counter, in front of the steps.
	m.block(Vector3(0.8, 1.1, 5.2), TarryPaint.WOOD, Vector3(-3.1, 0.65, 0.4))
	m.trim(Vector3(1.0, 0.1, 5.4), TarryPaint.BOARD, Vector3(-3.1, 1.24, 0.4))
	for mug in 6:
		m.trim(Vector3(0.14, 0.18, 0.14), TarryPaint.BRASS.darkened(chance.randf() * 0.3), Vector3(-3.1 + chance.randf_range(-0.3, 0.3), 1.38, -1.8 + mug * 0.8))
	for index in 4:
		var at := Vector3(0.6 + (index % 2) * 3.4, 0.11, -3.0 + (index / 2) * 5.4)
		Household.table(m, at, chance.randf_range(-8, 8), Vector2(1.5, 1.0))
		Household.candle(m, at + Vector3(0.2, 0.84, 0.1))
		Household.chair(m, at + Vector3(0, 0, 1.0), 0.0 + chance.randf_range(-20, 20))
		if index != 2:
			Household.chair(m, at + Vector3(0, 0, -1.0), 180.0 + chance.randf_range(-20, 20))
	# A board for the tally of rounds, with far too many strokes.
	m.trim(Vector3(0.1, 1.5, 2.6), TarryPaint.SLATE_BOARD, Vector3(-6.82, 2.2, 0.4))
	for stroke in 60:
		m.trim(Vector3(0.02, 0.16, 0.025), TarryPaint.CHALK, Vector3(-6.75, 2.65 - (stroke / 15) * 0.28, -0.65 + (stroke % 15) * 0.14), Vector3(chance.randf_range(-12, 12), 0, 0))
	Household.lantern(m, Vector3(2.4, HIGH, -0.4), true, 1.6)
	Household.lantern(m, Vector3(-1.0, HIGH, 2.4), true, 1.3)


func _cellar(m: Masonry) -> void:
	var stone := TarryPaint.DARK_STONE
	const STEPS := 14
	var run := 7.0
	var x := -SIZE.x / 2.0 + 1.35
	var top := -SIZE.y / 2.0 + 1.5 + run
	for step in STEPS:
		m.trim(Vector3(1.9, 0.4, run / STEPS + 0.04), stone.lightened(0.1), Vector3(x, -0.2 - (step + 1) * CELLAR / STEPS + 0.12, top - (step + 0.5) * run / STEPS))
	var slope := atan2(CELLAR, run)
	m.bar(Vector3(1.9, 0.4, Vector2(run, CELLAR).length() + 0.3), Vector3(x, -CELLAR / 2.0 + 0.05, top - run / 2.0) - Vector3(0, cos(slope), -sin(slope)) * 0.2, Vector3(-rad_to_deg(slope), 0, 0))
	# The room below: floor, four walls, and a way out toward the square.
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	m.block(Vector3(SIZE.x, 0.3, SIZE.y), stone, Vector3(0, -CELLAR - 0.15, 0))
	m.block(Vector3(SIZE.x - 2.4, 0.3, SIZE.y), TarryPaint.TIMBER, Vector3(1.2, -0.72, 0))
	Wall.raise(m, Vector2(-w, -d), Vector2(-w, d), -CELLAR, CELLAR, 0.4, stone)
	Wall.raise(m, Vector2(w, d), Vector2(w, -d), -CELLAR, CELLAR - 0.2, 0.4, stone, [Rect2(7.6, 0.0, 2.0, 2.5)])
	Wall.raise(m, Vector2(w, -d), Vector2(-w, -d), -CELLAR, CELLAR - 0.2, 0.4, stone)
	Wall.raise(m, Vector2(-w, d), Vector2(w, d), -CELLAR, CELLAR - 0.2, 0.4, stone)
	for index in 7:
		Household.barrel(m, Vector3(-2.6 + index * 1.05, -CELLAR, 4.6), 1.0 + 0.1 * (index % 3))
	for index in 3:
		Household.barrel(m, Vector3(-1.6 + index * 1.05, -CELLAR + 0.95, 4.6), 1.0)
	Household.crate(m, Vector3(4.6, -CELLAR, 3.6), 1.1, 12)
	Household.crate(m, Vector3(-2.2, -CELLAR, -4.4), 0.9, -8)
	# Spades and a barrow: someone has been digging.
	for spade in 5:
		m.trim(Vector3(0.05, 1.4, 0.05), TarryPaint.WOOD, Vector3(6.6, -CELLAR + 0.75, 1.0 + spade * 0.3), Vector3(0, 0, 8 + spade))
		m.trim(Vector3(0.04, 0.34, 0.24), TarryPaint.IRON, Vector3(6.74, -CELLAR + 0.17, 1.0 + spade * 0.3), Vector3(0, 0, 8 + spade))
	Household.lantern(m, Vector3(1.0, -0.86, 0.6), true, 1.2)


func _furnish() -> void:
	_write("LAST ROUND", Vector3(-3.4, 1.4, 1.9), 2.4)
	_write("Whoever has the watch eats free.", Vector3(-3.1, 1.3, -1.4), 2.2)
