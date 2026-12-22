class_name BrokenPaving
extends Landmark
## Where the square gave way: slabs that broke along the rim, and cobbles that came loose.
## Some of them have not come down yet.

const SEED := 91
const SLABS := 54
const COBBLES := 110
## Kept clear in front of the stairs, in degrees to either side.
const WAY_IN := 14.0


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	for slab in SLABS:
		var degrees := slab * 360.0 / SLABS + chance.randf_range(-2.0, 2.0)
		if absf(wrapf(degrees - 90.0, -180.0, 180.0)) > WAY_IN and chance.randf() < 0.72:
			_slab(m, degrees, chance)
	for cobble in COBBLES:
		_cobble(m, 700 + cobble, chance)


## Tips toward the middle, with its outer edge up.
func _slab(m: Masonry, degrees: float, chance: RandomNumberGenerator) -> void:
	var size := Vector3(chance.randf_range(0.7, 1.25), 0.17, chance.randf_range(0.7, 1.3))
	var at := _on_paving(degrees, Hollow.RIM_RADIUS - chance.randf_range(0.4, 1.9))
	var tone := TarryPaint.STONE.lerp(TarryPaint.PALE_STONE, chance.randf() * 0.7)
	m.at(at, -degrees, func() -> void:
		m.trim(size, tone, Vector3(0, 0.02, 0), Vector3(chance.randf_range(-7, 7), chance.randf_range(-14, 14), chance.randf_range(20, 34))))


func _cobble(m: Masonry, seed: int, chance: RandomNumberGenerator) -> void:
	var away := lerpf(Hollow.FLOOR_RADIUS - 1.0, Hollow.RIM_RADIUS + 1.0, sqrt(chance.randf()))
	var at := _on_paving(chance.randf() * 360.0, away)
	var up := chance.randf_range(0.25, 2.2) if chance.randf() < 0.3 else 0.05
	var size := Vector3(chance.randf_range(0.26, 0.44), chance.randf_range(0.2, 0.28), chance.randf_range(0.24, 0.38))
	Boulder.raise(m, at + Vector3.UP * up, size, seed, TarryPaint.STONE.lerp(TarryPaint.PALE_STONE, chance.randf()))


## Seen from the middle of the square.
static func _on_paving(degrees: float, away: float) -> Vector3:
	var out := Vector2.from_angle(deg_to_rad(degrees)) * away
	return Vector3(out.x, Hollow.height(away), out.y)
