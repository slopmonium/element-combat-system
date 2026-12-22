class_name SlateRoof
extends RefCounted
## A gabled roof with rows of slates, each lying over the one below. Its ridge runs along X.

const ROWS := 7
const EAVES := 0.55

var across := 8.0
var half := 4.0
## Height as a share of half the depth. Up to 1 one can walk on it.
var pitch := 0.92
var slate := TarryPaint.SLATE[0]
var gable := TarryPaint.PLASTER[0]


func _init(wide: float, deep: float, steepness: float, tiles: Color, wall: Color) -> void:
	across = wide
	half = deep / 2.0
	pitch = steepness
	slate = tiles
	gable = wall


func height() -> float:
	return half * pitch


## [param low] is where the walls end.
func raise(m: Masonry, low: float, chance: RandomNumberGenerator, closed := true) -> void:
	var angle := atan(pitch)
	var long := half / cos(angle) + EAVES
	var ridge := Vector3(0, low + height(), 0)
	if closed:
		var filling := PrismMesh.new()
		filling.size = Vector3(half * 2.0, height(), across - 0.1)
		m.shape(PartMesh.new().add(filling, gable.darkened(0.08), Vector3(0, low + height() / 2.0, 0), Vector3(0, 90, 0)))
	for side: float in [-1.0, 1.0]:
		var down := Vector3(0, -sin(angle), side * cos(angle))
		var out := Vector3(0, cos(angle), side * sin(angle))
		var tilt := Vector3(side * rad_to_deg(angle), 0, 0)
		for row in ROWS:
			var tone := slate.darkened(chance.randf_range(0.0, 0.16)).lerp(TarryPaint.DARK_STONE, chance.randf() * 0.2)
			var at := ridge + down * long * (row + 0.5) / ROWS + out * 0.10
			_row(m, Vector3(across + EAVES * 1.6 + chance.randf_range(-0.1, 0.1), 0.16, long / ROWS + 0.12), tone, at, side * (rad_to_deg(angle) - 3.0), chance.randf() * 7.0)
		m.bar(Vector3(across + EAVES * 1.6, 0.3, long), ridge + down * long / 2.0 + out * 0.04, tilt)
		for end: float in [-1.0, 1.0]:
			m.trim(Vector3(0.14, 0.26, long + 0.1), TarryPaint.TIMBER, ridge + down * long / 2.0 + out * 0.02 + Vector3(end * (across / 2.0 + EAVES * 0.7), 0, 0), tilt)
	m.block(Vector3(across + EAVES * 1.7, 0.24, 0.36), slate.darkened(0.25), ridge + Vector3(0, 0.16, 0))


## Two courses of slates in one piece, which the pattern draws apart.
func _row(m: Masonry, size: Vector3, tone: Color, at: Vector3, tilt: float, along: float) -> void:
	const COURSES := 0.84 # how much of the pattern two courses take
	var part := PartMesh.new().box(size, tone, Vector3.ZERO)
	Grain.lay(part, false, Vector2(along, 0))
	for index in part.uvs.size():
		part.uvs[index].y *= COURSES / size.z * signf(tilt)
	m.shape(part, Transform3D(Basis.from_euler(Vector3(deg_to_rad(tilt), 0, 0)), at))
