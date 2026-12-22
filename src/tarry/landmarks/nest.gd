class_name Nest
extends Landmark
## What the lampwings made out of the town's curtains, at the far end of the wave.

const RADIUS := 2.5
const STRIPS := 120


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 71
	var bowl := PartMesh.new().loft([[-0.9, 1.6, 1.6], [0.1, RADIUS, RADIUS], [0.55, RADIUS - 0.15, RADIUS - 0.15], [0.5, RADIUS - 0.6, RADIUS - 0.6], [0.05, 1.2, 1.2], [0.0, 0.01, 0.01]], TarryPaint.LINEN.darkened(0.35), 18)
	m.shape(bowl)
	m.solid(bowl)
	for strip in STRIPS:
		var turn := chance.randf() * 360.0
		var tone: Color = TarryPaint.LINEN if chance.randf() < 0.45 else TarryPaint.ACCENTS[chance.randi() % TarryPaint.ACCENTS.size()].lightened(0.1)
		m.at(Vector3.ZERO, turn, func() -> void:
			var out := RADIUS + chance.randf_range(-0.55, 0.12)
			m.trim(Vector3(chance.randf_range(0.7, 1.7), 0.05, chance.randf_range(0.14, 0.34)), tone, Vector3(0, chance.randf_range(-0.1, 0.62), out), Vector3(chance.randf_range(-50, 50), chance.randf_range(-16, 16), chance.randf_range(-14, 14))))
	# Curtain rods, still with their rings, and what else was at the window.
	for rod in 5:
		m.trim(Vector3(0.05, 0.05, 2.1), TarryPaint.BRASS, Vector3(chance.randf_range(-1.6, 1.6), 0.75, chance.randf_range(-1.6, 1.6)), Vector3(chance.randf_range(-24, 24), chance.randf() * 180.0, 0))
	for egg in 5:
		m.shape(PartMesh.new().ball(0.2, TarryPaint.PALE_STONE.lightened(0.3), Vector3(cos(egg * 1.3) * 0.5, 0.2, sin(egg * 1.3) * 0.5), Vector3(0.85, 1.15, 0.85)))


func _furnish() -> void:
	_write("Moths at every window, once.\nNow they only come to one light.", Vector3(0, 0.9, 0), 3.8)
