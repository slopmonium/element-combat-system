class_name LidPainting
## What is painted on the inside of the closed eye's lid. All of it has clear alpha, or moss would
## grow on it.

## How much larger the picture is than the numbers say.
const LARGER := 1.3
const NIGHT := Color("4a4687", 0.0)
const DUSK := Color("8a5a7e", 0.0)
const HALO := Color("d99a72", 0.0)
const EARTH := Color("6f8a5c", 0.0)
const FUR := Color("7a3f36", 0.0)
const DARK_FUR := Color("4f2a30", 0.0)
const BONE := Color("ecdcbc", 0.0)
const CHILD := Color("8fc3d8", 0.0)
const SKIN := Color("e8b58c", 0.0)
const HAIR := Color("33222c", 0.0)
const PETALS := Color("f2c6d4", 0.0)


static func paint(middle: Vector3, radius: float) -> PartMesh:
	var wall := VaultPaint.new(middle, radius, LARGER)
	_sky(wall)
	_beast(wall)
	_child(wall)
	_head(wall)
	_flowers(wall)
	return wall.part


static func _sky(wall: VaultPaint) -> void:
	wall.disc(Vector2(0.2, 1.1), 3.0, DUSK, 28)
	wall.disc(Vector2(0.2, 1.1), 2.45, HALO, 26)
	var chance := RandomNumberGenerator.new()
	chance.seed = 12
	for star in 30:
		var at := Vector2.from_angle(chance.randf_range(0.12, PI - 0.12)) * Vector2(chance.randf_range(3.6, 6.2), chance.randf_range(2.6, 3.2)) + Vector2(0.2, 0.3)
		var size := chance.randf_range(0.07, 0.17)
		wall.patch([at + Vector2(0, size * 1.7), at + Vector2(size * 0.4, 0), at + Vector2(0, -size * 1.7), at + Vector2(-size * 0.4, 0)], BONE)
		wall.patch([at + Vector2(size * 1.2, 0), at + Vector2(0, size * 0.4), at + Vector2(-size * 1.2, 0), at + Vector2(0, -size * 0.4)], BONE)
	wall.patch(_hill(), EARTH)


## From one corner of the lid to the other, and down to where the lid ends.
static func _hill() -> PackedVector2Array:
	const STEPS := 24
	var outline: PackedVector2Array = []
	for step in STEPS + 1:
		var x := lerpf(-6.2, 6.2, float(step) / STEPS)
		outline.append(Vector2(x, -0.3 + 0.16 * sin(x * 0.9 + 0.6) + 0.012 * x * x))
	outline.append_array([Vector2(3.4, -1.5), Vector2(0.0, -2.0), Vector2(-3.4, -1.5)])
	return outline


## It lies curled up, larger than the hill it lies on.
static func _beast(wall: VaultPaint) -> void:
	for spike in 9: # its mane, from the neck to the haunch
		var share := spike / 8.0
		var root := Vector2(-2.2, 1.35).bezier_interpolate(Vector2(-1.2, 2.7), Vector2(1.6, 2.7), Vector2(2.75, 1.2), share)
		var away := (root - Vector2(0.3, 0.0)).normalized()
		var aside := away.orthogonal() * 0.27
		wall.patch([root - aside, root + away * (0.62 - 0.03 * spike) + aside * 1.2, root + aside, root - away * 0.4], DARK_FUR)
	wall.blob([Vector2(-2.7, -0.5), Vector2(-2.8, 0.5), Vector2(-2.1, 1.55), Vector2(-0.7, 2.15), Vector2(1.0, 2.2), Vector2(2.4, 1.6), Vector2(3.1, 0.4), Vector2(2.8, -0.7), Vector2(1.3, -1.0), Vector2(-1.2, -1.0)], FUR)
	for rib in 5:
		var at := -1.15 + rib * 0.62
		wall.stroke([Vector2(at, 1.75 - 0.06 * absf(rib - 2.0)), Vector2(at + 0.30, 1.15), Vector2(at + 0.22, 0.45)], [0.03, 0.085, 0.02], BONE)
	wall.stroke([Vector2(1.35, 0.55), Vector2(2.0, 0.75), Vector2(2.55, 0.3), Vector2(2.35, -0.5)], [0.03, 0.07, 0.07, 0.03], DARK_FUR)
	wall.stroke([Vector2(2.7, -0.55), Vector2(2.2, -1.15), Vector2(0.9, -1.32), Vector2(-0.5, -1.18)], [0.34, 0.28, 0.21, 0.05], FUR)
	wall.stroke([Vector2(0.25, -1.29), Vector2(-0.1, -1.25), Vector2(-0.5, -1.18)], [0.17, 0.13, 0.04], BONE)


## Asleep against it.
static func _child(wall: VaultPaint) -> void:
	wall.blob([Vector2(0.15, -0.95), Vector2(0.10, -0.35), Vector2(0.40, 0.02), Vector2(0.80, -0.12), Vector2(1.10, -0.60), Vector2(1.30, -0.98), Vector2(0.70, -1.08)], CHILD)
	wall.disc(Vector2(0.28, 0.16), 0.27, HAIR)
	wall.disc(Vector2(0.20, 0.10), 0.205, SKIN)
	wall.stroke([Vector2(0.08, 0.08), Vector2(0.14, 0.045), Vector2(0.20, 0.08)], [0.012, 0.018, 0.012], HAIR)
	wall.stroke([Vector2(0.42, -0.22), Vector2(0.05, -0.42), Vector2(-0.42, -0.30)], [0.09, 0.075, 0.06], SKIN)


static func _head(wall: VaultPaint) -> void:
	wall.blob([Vector2(-3.3, -0.55), Vector2(-3.25, 0.15), Vector2(-2.6, 0.62), Vector2(-1.75, 0.45), Vector2(-0.95, 0.02), Vector2(-0.52, -0.38), Vector2(-0.70, -0.86), Vector2(-1.6, -1.02), Vector2(-2.7, -0.98)], FUR.lightened(0.10))
	wall.stroke([Vector2(-3.1, 0.35), Vector2(-3.55, 0.95), Vector2(-3.5, 1.5)], [0.20, 0.14, 0.02], BONE) # its horns, laid back
	wall.stroke([Vector2(-2.6, 0.5), Vector2(-2.95, 1.05), Vector2(-2.85, 1.55)], [0.19, 0.13, 0.02], BONE)
	wall.stroke([Vector2(-2.45, -0.02), Vector2(-2.1, -0.20), Vector2(-1.72, -0.06)], [0.02, 0.055, 0.02], HAIR)
	wall.stroke([Vector2(-2.55, 0.25), Vector2(-2.05, 0.28), Vector2(-1.6, 0.12)], [0.03, 0.075, 0.03], DARK_FUR)
	wall.disc(Vector2(-0.82, -0.20), 0.065, DARK_FUR, 8)
	wall.stroke([Vector2(-0.62, -0.62), Vector2(-1.2, -0.70), Vector2(-1.9, -0.62)], [0.015, 0.03, 0.015], DARK_FUR)
	for fang: float in [-0.85, -1.25]:
		wall.patch([Vector2(fang - 0.07, -0.66), Vector2(fang + 0.07, -0.65), Vector2(fang, -0.9)], BONE)


static func _flowers(wall: VaultPaint) -> void:
	for flower: Vector2 in [Vector2(-3.9, -0.75), Vector2(-3.4, -1.25), Vector2(1.75, -1.0), Vector2(3.45, -0.8), Vector2(3.9, -1.15), Vector2(-4.4, -1.1), Vector2(4.5, -0.65), Vector2(1.45, -0.72)]:
		for petal in 5:
			wall.disc(flower + Vector2.from_angle(TAU * petal / 5.0 + 0.3) * 0.105, 0.075, PETALS, 7)
		wall.disc(flower, 0.055, HALO, 6)
