class_name Candle
## Candles that burn by themselves.

const WAX := Color("efe2c6")
const FLAME := Color("ffd27a")


## [param at] is the middle of its foot.
static func stand(m: Masonry, at: Vector3, high: float, thick := 0.09) -> void:
	m.shape(PartMesh.new().cone(thick, thick * 1.15, high, WAX, at + Vector3.UP * high / 2.0))
	m.shape(PartMesh.new().cone(thick * 1.9, thick * 2.2, 0.05, WAX.darkened(0.12), at + Vector3.UP * 0.025))
	m.glow.merge(PartMesh.new().strand(Vector3.ZERO, Vector3(0.02, 0.12, 0), Vector3(0, 0.27, 0), 0.055, FLAME, Vector3.BACK, 0.9), m.place * Transform3D(Basis.IDENTITY, at + Vector3.UP * high))
