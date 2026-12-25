class_name WarDrums
extends CommonsStonework
## Three drums on a ledge over the pass between the Fang's land and the Torch's. Whoever
## strikes one is heard in both.

## One of the drums was struck, here.
signal beaten(at: Vector3)

const LAND := Emblem.Id.FANG
## Where the ledge is on the ridge, and its size.
const ALONG := 112.2
const HIGH := 2.7
const LEDGE := Vector3(9.0, 5.0, 4.2)
const APART := 2.9


func _ready() -> void:
	super()
	for index in 3:
		var drum := WarDrum.new()
		drum.transform = _place() * Transform3D(Basis(Vector3.UP, (1 - index) * 0.22), Vector3((index - 1) * APART, 0, -0.7 + 0.35 * absf(index - 1)))
		drum.beaten.connect(func() -> void: beaten.emit(drum.global_position + _place().basis.z * 3.0))
		add_child(drum)


## The top of the ledge, with +Z toward the pass.
static func _place() -> Transform3D:
	var pass_at := Ridge.spot(LAND, Ridge.PASS, 0.0)
	var at := Ridge.spot(LAND, ALONG, 0.0)
	var toward := (pass_at - at).normalized()
	return Transform3D(Basis(Vector3.UP, atan2(toward.x, toward.y)), Vector3(at.x, CommonsRelief.height(pass_at) + HIGH, at.y))


func _raise(m: Masonry) -> void:
	m.within(_place(), func() -> void:
		m.block(LEDGE, WorldMaterial.WORN, Vector3(0, -LEDGE.y / 2.0, 0))
		m.trim(Vector3(LEDGE.x + 0.3, 0.3, LEDGE.z + 0.3), WorldMaterial.PALE, Vector3(0, -0.13, 0))
		m.block(Vector3(1.7, 4.0, 2.6), WorldMaterial.WORN, Vector3(LEDGE.x / 2.0 + 0.8, -2.0 - HIGH / 2.0, 0.6)))
	for side: float in [-1.0, 1.0]:
		m.within(_place() * Transform3D(Basis.IDENTITY, Vector3(side * LEDGE.x * 0.47, 0, 1.4)), func() -> void:
			Timber.pole(m, Vector3(0, -0.4, 0), Vector3(0, 2.6, 0), 0.08)
			m.shape(RoyalStone.emblem(LAND if side < 0.0 else Emblem.Id.TORCH, EmblemCatalog.color_of(LAND if side < 0.0 else Emblem.Id.TORCH).darkened(0.15)), Transform3D(Basis.from_scale(Vector3.ONE * 0.45), Vector3(0, 2.2, 0.17)))
			m.trim(Vector3(1.1, 1.1, 0.08), Timber.PALE, Vector3(0, 2.2, 0.1)))
