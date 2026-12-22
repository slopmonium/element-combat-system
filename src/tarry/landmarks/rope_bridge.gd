class_name RopeBridge
extends Landmark
## Tied between a chimney and a tree by whoever climbed here first. It was swinging when it
## stopped.

const FROM := Vector3(-18.6, 31.5, -31.0)
const TO := Vector3(0.6, 33.9, -23.4)
const PLANKS := 34
const SAG := 1.1


## Built in the world's own space: the node stands at its origin.
func _raise(m: Masonry) -> void:
	var flat := (TO - FROM) * Vector3(1, 0, 1)
	for index in PLANKS + 1:
		var share := float(index) / PLANKS
		var frame := frame_at(share)
		if index in [11, 20, 21]:
			continue
		m.within(frame, func() -> void: m.block(Vector3(1.9, 0.09, flat.length() / PLANKS * 0.86), TarryPaint.BOARD.darkened(0.2 * fposmod(index * 0.37, 1.0)), Vector3.ZERO))
	for side: float in [-0.98, 0.98]:
		for high: float in [0.0, 0.95]:
			var last := frame_at(0.0) * Vector3(side, high, 0)
			for index in range(1, 13):
				var next := frame_at(index / 12.0) * Vector3(side, high, 0)
				Household.rope(m, last, next, 0.07 if high > 0.0 else 0.09)
				last = next
		for index in range(0, 13):
			var frame := frame_at(index / 12.0)
			Household.rope(m, frame * Vector3(side, 0, 0), frame * Vector3(side, 0.95, 0), 0.04)
	for end: Vector3 in [FROM, TO]:
		for side: float in [-1.1, 1.1]:
			m.within(Transform3D(Basis.looking_at(flat), end), func() -> void: m.block(Vector3(0.18, 2.2, 0.18), TarryPaint.TIMBER, Vector3(side, 0.3, 0)))


## Where a plank lies, and how far the swing had tipped it.
static func frame_at(share: float) -> Transform3D:
	var facing := Basis.looking_at((TO - FROM) * Vector3(1, 0, 1))
	var swing := sin(share * PI)
	var at := FROM.lerp(TO, share) + Vector3.DOWN * SAG * 4.0 * share * (1.0 - share) + facing.x * swing * 1.3
	return Transform3D(facing * Basis(Vector3.BACK, deg_to_rad(-13.0) * swing), at)
