class_name Scree
extends Landmark
## Rocks and lumps of earth that did come down: around the square, at the foot of the wave,
## and some that stick out of its side.

const SEED := 71
const FALLEN := 120
const STUCK := 54


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	for rock in FALLEN:
		var degrees := chance.randf_range(EarthWave.FROM + 4.0, EarthWave.TO - 4.0)
		var away := TownPlan.SQUARE_RADIUS + 0.8 + absf(chance.randfn()) * 3.6
		var at := TownPlan.SQUARE + Vector2.from_angle(deg_to_rad(degrees)) * away
		var wide := minf(chance.randf_range(0.18, 0.5) / maxf(1.0 - chance.randf(), 0.22), 1.7)
		_rock(m, Vector3(at.x, TarryLand.height(at) + wide * 0.12, at.y), wide, rock, chance, wide > 0.8)
	for rock in STUCK:
		var degrees := chance.randf_range(EarthWave.FROM + 30.0, EarthWave.TO - 30.0)
		_rock(m, EarthWave.surface(degrees, chance.randf_range(1.0, 6.4)), chance.randf_range(0.7, 2.6), 500 + rock, chance, false)


static func _rock(m: Masonry, at: Vector3, wide: float, seed: int, chance: RandomNumberGenerator, firm: bool) -> void:
	var tone := TarryPaint.STONE.lerp(TarryPaint.DARK_STONE, chance.randf())
	Boulder.raise(m, at, Vector3(chance.randf_range(0.8, 1.3), chance.randf_range(0.6, 0.95), chance.randf_range(0.8, 1.2)) * wide, seed, tone, firm)
