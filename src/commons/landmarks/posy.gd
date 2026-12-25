class_name Posy
## A few cut flowers.

const STEM := Color("6f9a58")
const PETALS: Array[Color] = [Color("e8788f"), Color("fbe6c8"), Color("e9b04e"), Color("b98fd0")]


## [param at] is where they are held together. [param lying] is the way they point if they lie.
static func hold(m: Masonry, at: Vector3, count: int, seed: int, lying := Vector3.ZERO) -> void:
	for flower in count:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * flower / count + seed)
		var tip := at + (way * 0.10 + Vector3.UP * (0.20 + 0.05 * (flower % 3)) if lying.is_zero_approx() else lying * (0.34 + 0.07 * (flower % 3)) + way * 0.07 * Vector3(1, 0, 1) + Vector3.UP * 0.05)
		m.shape(PartMesh.new().sweep([at, tip], [0.008, 0.008], STEM, Vector3.BACK, 1.0, 3))
		var tone := PETALS[(flower + seed) % PETALS.size()]
		m.shape(PartMesh.new().ball(0.055, tone, tip, Vector3(1, 0.65, 1)))
		m.shape(PartMesh.new().ball(0.022, PETALS[2].darkened(0.2), tip + Vector3.UP * 0.03))
