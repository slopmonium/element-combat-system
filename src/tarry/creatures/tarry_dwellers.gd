class_name TarryDwellers
## Which creatures live in Tarry, and where.

const LAMPWING: EnemyDefinition = preload("res://data/creatures/lampwing.tres")
const TENANT: EnemyDefinition = preload("res://data/creatures/tenant.tres")

const LAMPWINGS: Array[Vector3] = [
	# The graveyard.
	Vector3(29, 5.3, 17), Vector3(33, 5.3, 12),
	# The church in the air.
	Vector3(20.5, 45.7, -44), Vector3(23.5, 45.7, -49),
	# Their nest.
	Vector3(39, 36.4, -76.5), Vector3(43.4, 36.4, -76), Vector3(42.4, 36.4, -71.4),
]
const TENANTS: Array[Vector3] = [Vector3(-51, 5.3, 9), Vector3(-30, 0.4, -59), Vector3(24, 0.4, -63)]


static func all() -> Array[Inhabitant]:
	var result: Array[Inhabitant] = []
	for at in LAMPWINGS:
		result.append(Inhabitant.new(LAMPWING, Emblem.Id.NONE, at))
	for at in TENANTS:
		result.append(Inhabitant.new(TENANT, Emblem.Id.NONE, at))
	return result
