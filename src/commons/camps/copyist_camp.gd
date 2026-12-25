class_name CopyistCamp
extends CampSite
## A desk for everybody who copies here, all the same, and pages wherever one looks: on the
## ground, and on lines to dry.

const HIGH := 0.88
## How far from whoever stands at it the middle of a desk is.
const AHEAD := 0.68
const WORDS := "The same page, over and over. Further down the pile it says something else."


func _ready() -> void:
	super()
	for member in _definition.members:
		var inscription := Inscription.new(WORDS, 2.0)
		inscription.position = low(_desk_of(member)) + Vector3.UP
		add_child(inscription)


func _raise(m: Masonry) -> void:
	super(m)
	for member in _definition.members:
		var at := _desk_of(member)
		m.at(low(at), rad_to_deg(atan2(at.x, at.y)), _desk.bind(m))
	for line: Vector4 in [Vector4(-8.2, -3.4, -3.6, -8.0), Vector4(3.8, -8.0, 8.3, -3.0), Vector4(8.4, 2.6, 5.4, 7.0)]:
		_line(m, Vector2(line.x, line.y), Vector2(line.z, line.w))
	m.up_close(func() -> void: Books.strew(m, low, Vector2(1.6, 9.4), 120, 31))
	for stack: Vector3 in [Vector3(-6.9, 0.6, 5), Vector3(7.0, -0.9, 7), Vector3(-1.7, 7.0, 6), Vector3(2.0, -7.3, 5)]:
		Books.pile(m, low(Vector2(stack.x, stack.y)), int(stack.z), int(stack.x * 5.0) + 60)


## Between somebody and the middle, which they look at. The site has the court on its +Z side.
func _desk_of(member: CampMember) -> Vector2:
	var at := Vector2(member.offset.x, -member.offset.y)
	return at - at.normalized() * AHEAD


## Written at from +Z.
func _desk(m: Masonry) -> void:
	m.block(Vector3(1.35, 0.07, 0.72), Timber.PALE, Vector3(0, HIGH, 0))
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		m.trim(Vector3(0.09, HIGH + 0.3, 0.09), Timber.WOOD, Vector3(corner.x * 0.6, HIGH / 2.0 - 0.18, corner.y * 0.29))
	m.bar(Vector3(1.35, HIGH, 0.6), Vector3(0, HIGH / 2.0, 0))
	m.trim(Vector3(0.36, 0.05, 0.46), Books.PAPER, Vector3(0.02, HIGH + 0.06, 0.10), Vector3(0, 4, 0))
	m.trim(Vector3(0.34, 0.16, 0.44), Books.PAPER.lerp(Books.EDGE, 0.4), Vector3(0.45, HIGH + 0.11, 0.0), Vector3(0, -7, 0))
	m.shape(PartMesh.new().cone(0.045, 0.065, 0.11, WorldMaterial.DEEP, Vector3(-0.40, HIGH + 0.09, 0.04)))
	m.shape(PartMesh.new().sweep([Vector3(-0.40, HIGH + 0.12, 0.04), Vector3(-0.44, HIGH + 0.3, -0.02), Vector3(-0.55, HIGH + 0.46, -0.06)], [0.008, 0.035, 0.008], Books.PAPER, Vector3.BACK, 0.25, 4))
	Candle.stand(m, Vector3(-0.55, HIGH + 0.03, -0.22), 0.17, 0.04)


## A cord between two poles, with pages that were hung up to dry.
func _line(m: Masonry, from: Vector2, to: Vector2) -> void:
	const TOP := 2.15
	const PAGES := 9
	for end: Vector2 in [from, to]:
		Timber.pole(m, low(end) + Vector3.DOWN * 0.3, low(end) + Vector3.UP * (TOP + 0.12), 0.06)
	var first := low(from) + Vector3.UP * TOP
	var last := low(to) + Vector3.UP * TOP
	var hung := func(share: float) -> Vector3: return first.lerp(last, share) + Vector3.DOWN * 0.34 * 4.0 * share * (1.0 - share)
	var cord: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in 9:
		cord.append(hung.call(step / 8.0))
		widths.append(0.014)
	m.shape(PartMesh.new().sweep(cord, widths, Color("cdb79a"), Vector3.UP, 1.0, 4))
	var along := rad_to_deg(atan2(-(last - first).z, (last - first).x))
	for page in PAGES:
		var at: Vector3 = hung.call((page + 0.8) / (PAGES + 0.6))
		m.trim(Vector3(0.32, 0.44, 0.012), Books.PAPER.lerp(Books.EDGE, 0.35 * fmod(page * 0.618, 1.0)), at + Vector3.DOWN * 0.22, Vector3(6.0 * sin(page * 2.2), along, 0))


func _fire_size() -> float:
	return 0.9
