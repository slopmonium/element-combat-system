class_name Thicket
extends Landmark
## What grows by itself between the terraces: ivy over their walls, and bushes below them.

const SEED := 88


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	_wall(m, TownPlan.UPPER_FIELD.position.x, TownPlan.UPPER_FIELD.end.x, TownPlan.UPPER_EDGE, TownPlan.MIDDLE, TownPlan.UPPER, chance)
	_wall(m, TownPlan.MIDDLE_FIELD.position.x, TownPlan.MIDDLE_FIELD.end.x, TownPlan.MIDDLE_EDGE, TownPlan.LOWER, TownPlan.MIDDLE, chance)


func _wall(m: Masonry, west: float, east: float, edge: float, low: float, high: float, chance: RandomNumberGenerator) -> void:
	var along := west + 3.0
	while along < east - 2.0:
		if absf(along) > TownPlan.STREET + 3.5:
			var turned := chance.randf() < 0.35
			match chance.randi() % 4:
				0, 1:
					Ivy.hang(m, Vector3(along, high + 0.9, edge + 0.08), Vector3.RIGHT, Vector3.FORWARD, Vector2(chance.randf_range(2.2, 4.5), chance.randf_range(1.6, 3.6)), chance, turned)
				2:
					Ivy.climb(m, Vector3(along, low - 0.1, edge), Vector3.RIGHT, Vector3.FORWARD, Vector2(chance.randf_range(1.6, 3.0), chance.randf_range(2.4, 4.4)), chance, turned)
				3:
					Shrub.grow(m, Vector3(along, low - 0.05, edge - 0.9), chance.randf_range(0.5, 0.9), chance, turned)
		along += chance.randf_range(3.2, 7.5)
