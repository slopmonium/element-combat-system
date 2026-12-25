class_name HearthTree
extends CommonsStonework
## The landmark of the Cradle's land: a tree so old that its roots are a hall. The fire in it
## never goes out. Nobody can fight there, and whoever stands by the fire recovers.

const LAND := Emblem.Id.CRADLE
const OUT := 140.0
## The room inside, and how far around the tree there is peace.
const ROOM := 5.7
const PEACE := 11.0
## The way in looks toward the court.
const BARK := Color("957870")
const INSIDE := Color("9a746c")
const OLD := Color("9d7d74")
const EMBER := Color("ffb36a")
## How far the light of the fire reaches along the walls.
const GLOW := 8.5
## Where the flames stand, and how large they are.
const FLAMES: Array[Vector4] = [Vector4(0.05, 0.25, 0, 1.6), Vector4(-0.42, 0.12, 0.2, 1.15), Vector4(0.36, 0.12, 0.3, 1.0), Vector4(0.1, 0.12, -0.42, 1.25)]
## Where the benches stand around it, in degrees. The doors between them stay free.
const SEATS: Array[float] = [122.0, 160.0, 234.0, 306.0, 34.0]
const MENDING := Color("8fce86")
const CLOTHS: Array[Color] = [Color("c9657f"), Color("e6c79a"), Color("6f9a80"), Color("8f6a9c")]
const LANTERNS: Array[Vector3] = [Vector3(1.9, 4.4, 1.5), Vector3(-2.2, 4.1, 0.9), Vector3(0.6, 4.7, -2.3), Vector3(-1.5, 4.9, -1.9), Vector3(2.8, 3.8, -1.2)]
const WORDS := "It is warm here. The wood beside the fire is stacked for many years, by many hands."

var refuge := Refuge.new(ROOM, PEACE)

var _sparkles := true


## Its place, with +Z toward the court and the floor at 0.
static func place() -> Transform3D:
	var ahead := Emblem.direction(LAND)
	return Transform3D(Basis(Vector3.UP, atan2(-ahead.x, -ahead.y)), on_ground(CommonsPlan.spot(LAND, 0.0, OUT), 0.45))


func _ready() -> void:
	super()
	refuge.transform = place()
	add_child(refuge)
	for flame in FLAMES:
		var fire := CampFire.new()
		fire.scale = Vector3.ONE * flame.w
		fire.transform = place() * Transform3D(Basis(Vector3.UP, flame.w * 7.0), Vector3(flame.x, flame.y, flame.z)) * fire.transform
		add_child(fire)
	var cradle := HangingCradle.new()
	cradle.transform = place() * Transform3D(Basis(Vector3.UP, 0.6), Vector3(-3.0, 5.2, -2.8))
	add_child(cradle)
	var inscription := Inscription.new(WORDS, 2.4)
	inscription.position = place() * Vector3(2.65, 0.9, -3.65)
	add_child(inscription)
	refuge.soothed.connect(_let_sparks_rise)


func show_effects(effects: GraphicsQuality.Effects) -> void:
	_sparkles = effects != GraphicsQuality.Effects.SIMPLE


func _let_sparks_rise(at: Vector3) -> void:
	if _sparkles:
		var sparks := ParticleBurst.embers(MENDING, 7, 0.5)
		add_child(sparks)
		sparks.global_position = at + Vector3.UP * 0.2


func _mossiness() -> float:
	return 0.0


## Bark, not stone.
func _material() -> Material:
	return WorldMaterial.bark()


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		var tree := Carving.part("hearth_tree", [BARK, INSIDE, OLD])
		_warm(tree)
		m.body(tree)
		m.block(Vector3(11.6, 1.6, 11.6), INSIDE.darkened(0.25), Vector3(0, -0.8, 0))
		_hearth(m)
		for seat in SEATS.size():
			_seat(m, SEATS[seat], seat)
		for lantern in LANTERNS.size():
			_lantern(m, LANTERNS[lantern])
		_woodpile(m)
		_heights(m)
		m.up_close(_crockery.bind(m)))


## Paints the light of the fire on the walls around it.
static func _warm(tree: PartMesh) -> void:
	for index in tree.vertices.size():
		var at := tree.vertices[index]
		var out := Vector2(at.x, at.z).length()
		if out > 7.2 or at.y > 8.6 or tree.normals[index].dot(Vector3(at.x, 0, at.z)) > 0.0:
			continue
		var near := clampf(1.0 - at.distance_to(Vector3(0, 1.0, 0)) / GLOW, 0.0, 1.0)
		tree.colors[index] = tree.colors[index].lerp(EMBER, smoothstep(0.0, 0.7, near) * 0.6)


func _hearth(m: Masonry) -> void:
	for stone in 11:
		var way := Vector2.from_angle(TAU * stone / 11.0) * 1.32
		Boulder.raise(m, Vector3(way.x, 0.12, way.y), Vector3(0.7, 0.5, 0.52), stone + 60, WorldMaterial.DEEP)
	m.shape(PartMesh.new().cone(1.2, 1.25, 0.14, Color("3a2c33"), Vector3(0, 0.05, 0)))
	for log in 5:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * log / 5.0 + 0.3)
		Timber.pole(m, way * 1.0 + Vector3.UP * 0.12, way * -0.15 + Vector3.UP * 0.85, 0.12)


## A bench around the fire with something soft on it.
func _seat(m: Masonry, degrees: float, number: int) -> void:
	var way := Vector2.from_angle(deg_to_rad(degrees))
	m.at(Vector3(way.x * 3.25, 0, way.y * 3.25), rad_to_deg(atan2(-way.x, -way.y)), func() -> void:
		Timber.bench(m, Transform3D.IDENTITY, 2.1)
		m.trim(Vector3(0.95, 0.10, 0.46), CLOTHS[number % CLOTHS.size()], Vector3(-0.4 + 0.25 * (number % 3), 0.59, 0))
		m.trim(Vector3(0.95, 0.34, 0.04), CLOTHS[number % CLOTHS.size()].darkened(0.1), Vector3(-0.4 + 0.25 * (number % 3), 0.45, 0.235)))


func _lantern(m: Masonry, at: Vector3) -> void:
	m.shape(PartMesh.new().sweep([at + Vector3.UP * 0.25, Vector3(at.x * 0.86, 7.2, at.z * 0.86)], [0.018, 0.018], Timber.IRON, Vector3.BACK, 1.0, 4))
	m.shape(PartMesh.new().cone(0.03, 0.2, 0.14, Timber.IRON, at + Vector3.UP * 0.22))
	m.shape(PartMesh.new().cone(0.16, 0.16, 0.05, Timber.IRON, at + Vector3.DOWN * 0.17))
	m.glow.merge(PartMesh.new().ball(0.145, Color("ffd694"), at, Vector3(1, 1.15, 1)), m.place)


func _woodpile(m: Masonry) -> void:
	m.at(Vector3(3.0, 0, -4.15), -35.9, func() -> void:
		m.bar(Vector3(2.5, 1.5, 0.8), Vector3(0, 0.75, 0))
		for row in 6:
			for log in 9 - row % 2:
				var end := Vector3(-1.05 + log * 0.265 + 0.13 * (row % 2), 0.14 + row * 0.232, 0)
				m.shape(PartMesh.new().cone(0.13, 0.13, 0.78 + 0.08 * sin(row * 3.0 + log * 5.0), (Timber.PALE if (log * 3 + row) % 4 else Timber.WOOD), end, Vector3(90, 0, 0))))


## Lines in the wood beside the way in, each with a name: how tall somebody was.
func _heights(m: Masonry) -> void:
	const LINES: Array[Vector2] = [Vector2(0.62, 0), Vector2(0.80, 1), Vector2(0.94, 0), Vector2(1.08, 2), Vector2(1.17, 1), Vector2(1.31, 0), Vector2(1.44, 2), Vector2(1.52, 1), Vector2(1.70, 0)]
	const NAMES: Array[String] = ["MIRA", "ODD", "LEV"]
	const CHALK := Color("f0dcc0")
	Timber.pole(m, Vector3(2.75, -0.2, 4.55), Vector3(2.75, 2.35, 4.55), 0.17, Timber.PALE)
	m.bar(Vector3(0.36, 2.4, 0.36), Vector3(2.75, 1.2, 4.55))
	m.up_close(func() -> void:
		m.at(Vector3(2.75, 0, 4.55), 211.0, func() -> void:
			for line in LINES:
				m.trim(Vector3(0.26, 0.018, 0.02), CHALK, Vector3(0, line.x, 0.165))
				m.shape(BrushWriting.paint(NAMES[int(line.y)], 0.055, CHALK, int(line.x * 100)), Transform3D(Basis.IDENTITY, Vector3(0, line.x + 0.05, 0.176)))))


func _crockery(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 4
	for thing in 9:
		var way := Vector2.from_angle(TAU * thing / 9.0 + 0.5) * chance.randf_range(1.95, 2.35)
		var tone := CLOTHS[thing % CLOTHS.size()].lerp(WorldMaterial.PALE, 0.35)
		if thing % 3 == 0:
			m.shape(PartMesh.new().loft([[0.0, 0.10, 0.10], [0.10, 0.17, 0.17], [0.24, 0.15, 0.15], [0.32, 0.07, 0.07], [0.38, 0.09, 0.09]], tone, 9), Transform3D(Basis.IDENTITY, Vector3(way.x, 0, way.y)))
		else:
			m.shape(PartMesh.new().cone(0.075, 0.05, 0.11, tone, Vector3(way.x, 0.055, way.y)))
