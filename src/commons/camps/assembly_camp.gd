class_name AssemblyCamp
extends CampSite
## A bonfire with benches around it, a crate for whoever speaks, and painted boards.

## Where the speaker stands, out from the fire, and how high.
const STAGE := Vector2(0, -4.6)
const STAGE_HEIGHT := 1.0


func _raise(m: Masonry) -> void:
	super(m)
	m.at(low(STAGE), 0.0, func() -> void:
		Timber.crate(m, Vector3(1.9, STAGE_HEIGHT, 1.7), Vector3.ZERO, 3.0)
		Timber.crate(m, Vector3(0.9, 0.5, 0.8), Vector3(1.5, 0, 0.3), -16.0)
		Timber.crate(m, Vector3(1.0, 0.8, 0.9), Vector3(-1.7, 0, -0.4), 22.0))
	for seat: Vector3 in [Vector3(-5.4, 0.6, 78), Vector3(-4.6, 4.2, 48), Vector3(5.3, 0.2, -82), Vector3(4.9, 3.8, -52)]:
		Timber.bench(m, Transform3D(Basis(Vector3.UP, deg_to_rad(seat.z)), low(Vector2(seat.x, seat.y))), 2.4)
	for board: Vector3 in [Vector3(-3.6, -4.6, 24), Vector3(3.8, -4.4, -28), Vector3(-7.2, 2.6, 62), Vector3(7.0, 2.8, -66)]:
		m.at(low(Vector2(board.x, board.y)), board.z, _board.bind(m))


## A plank on a stick, with the emblem painted on it in haste.
func _board(m: Masonry) -> void:
	Timber.pole(m, Vector3(0, -0.3, 0), Vector3(0.08, 2.5, 0), 0.055)
	m.trim(Vector3(1.25, 0.95, 0.07), Timber.PALE, Vector3(0.05, 2.1, 0.08), Vector3(0, 0, 5))
	m.shape(RoyalStone.emblem(_emblem, EmblemCatalog.color_of(_emblem).darkened(0.2)), Transform3D(Basis(Vector3.BACK, 0.09).scaled_local(Vector3.ONE * 0.36), Vector3(0.05, 2.1, 0.125)))


func _fire_size() -> float:
	return 1.9


func _flag_place() -> Vector2:
	return STAGE + Vector2(0, -2.2)
