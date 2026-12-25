class_name Rocks
extends CommonsStonework
## Boulders that lie about in the lands, more of them at the feet of the ridges.

const SEED := 63
const SCATTERED := 60
const AT_RIDGES := 72
## On anything steeper they would roll away.
const STEEPEST := 0.8


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	var lands := LandDefinition.all()
	for index in SCATTERED:
		var out := chance.randf_range(76.0, 178.0)
		_lay(m, Vector2.from_angle(chance.randf() * TAU) * out, chance.randf_range(0.7, 1.9), index, lands, chance)
	for index in AT_RIDGES:
		var side := 1.0 if chance.randf() < 0.5 else -1.0
		var at := Ridge.spot(index % Emblem.COUNT as Emblem.Id, chance.randf_range(Ridge.FROM + 4.0, Ridge.TO), side * chance.randf_range(8.0, 13.0))
		_lay(m, at, chance.randf_range(1.0, 2.8), SCATTERED + index, lands, chance)


func _lay(m: Masonry, at: Vector2, wide: float, seed: int, lands: Array[LandDefinition], chance: RandomNumberGenerator) -> void:
	if CommonsRelief.slope(at) > STEEPEST or CommonsRelief.road(at) > 0.0 or lands[CommonsPlan.land_at(at)].is_kept_clear(at, 1.0) or RidgeSteps.is_near(at):
		return
	var size := Vector3(chance.randf_range(0.8, 1.3), chance.randf_range(0.6, 0.95), chance.randf_range(0.8, 1.2)) * wide
	Boulder.raise(m, on_ground(at, wide * 0.12), size, seed, WorldMaterial.WORN.lerp(WorldMaterial.DEEP, chance.randf()), true)
