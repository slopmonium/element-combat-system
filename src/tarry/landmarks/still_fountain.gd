class_name StillFountain
extends Landmark
## The fountain in the middle of town: only its stone. The water is a thing of its own.

const RIM := 3.6


func _raise(m: Masonry) -> void:
	var stone := PartMesh.new()
	stone.loft([[-0.2, 4.5, 4.5], [0.18, 4.5, 4.5], [0.18, RIM + 0.4, RIM + 0.4]], TarryPaint.DARK_STONE, 16)
	stone.loft([[0.18, RIM + 0.1, RIM + 0.1], [0.75, RIM, RIM], [0.75, RIM + 0.18, RIM + 0.18], [0.98, RIM + 0.18, RIM + 0.18], [0.98, RIM - 0.42, RIM - 0.42], [0.3, RIM - 0.42, RIM - 0.42], [0.3, 0.7, 0.7]], TarryPaint.STONE, 16)
	stone.loft([[0.3, 0.75, 0.75], [0.9, 0.5, 0.5], [1.9, 0.38, 0.38], [2.2, 0.6, 0.6], [2.45, 1.5, 1.5], [2.62, 1.55, 1.55], [2.62, 1.3, 1.3], [2.5, 0.35, 0.35], [3.3, 0.22, 0.22], [3.5, 0.32, 0.32], [3.7, 0.01, 0.01]], TarryPaint.PALE_STONE, 16)
	var cut := stone.faceted()
	m.shape(cut)
	m.solid(cut)


func _furnish() -> void:
	_write("Climb it if you like.\nEveryone has.", Vector3(0, 1.0, 4.0), 2.8)
