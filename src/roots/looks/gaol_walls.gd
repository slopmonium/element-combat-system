class_name GaolWalls
extends RefCounted
## One stretch of wall in the Gaol: posts that carry the vault, a gold band, and between the posts
## whatever a prison has on its walls. Everything is built with +Z leading into the room.

const EMBER := Color("ff6a24")
const DIM_EMBER := Color("8a2c12")
const CLOTH := Color("6b2438")
const HOLLOW := Color("1c151d")
const BAND := 6.1
const POST_WIDE := 0.8
## What there is between two posts.
enum Bay { BARE, WINDOW, CHAINS, BANNER }

var _wing: WingDefinition
var _broken: float
var _chance := RandomNumberGenerator.new()


func _init(wing: WingDefinition, room: RoomDefinition) -> void:
	_wing = wing
	_broken = room.broken
	_chance.seed = hash(room.title)


func raise(m: Masonry, stretch: RoomOutline.Stretch) -> void:
	_raise_face(m, stretch.length)
	var posts := stretch.posts()
	for along in posts:
		m.at(Vector3(along, 0, 0), 0.0, _raise_post.bind(m))
	for index in posts.size() - 1:
		var wide := posts[index + 1] - posts[index] - POST_WIDE
		if wide > 2.2:
			m.at(Vector3((posts[index] + posts[index + 1]) / 2.0, 0, 0), 0.0, _fill_bay.bind(m, wide))
	m.up_close(_lean_in.bind(m, stretch))


func _raise_face(m: Masonry, long: float) -> void:
	const THICK := RootsPlan.WALL
	var stone := _wing.walls
	m.trim(Vector3(long + THICK, _wing.high, THICK), stone.darkened(0.14), Vector3(0, _wing.high / 2.0, -THICK / 2.0))
	m.trim(Vector3(long, 0.9, 0.26), stone.darkened(0.32), Vector3(0, 0.45, 0.13))
	m.trim(Vector3(long, 0.16, 0.36), stone.darkened(0.2), Vector3(0, 0.96, 0.18))
	m.trim(Vector3(long, 0.14, 0.1), WorldMaterial.GOLD, Vector3(0, BAND, 0.05))
	m.trim(Vector3(long, 0.45, 0.4), stone.lightened(0.04), Vector3(0, GaolLook.SPRING - 0.2, 0.2))
	# Courses of larger stones, which catch the light of the torches.
	for course in 4:
		var at := -long / 2.0 + _chance.randf() * 1.4
		while at < long / 2.0 - 1.6:
			var wide := _chance.randf_range(1.1, 2.0)
			if _chance.randf() < 0.42:
				m.trim(Vector3(wide, 1.02, 0.1), stone.darkened(_chance.randf_range(0.02, 0.2)), Vector3(at + wide / 2.0, 1.65 + course * 1.12, 0.03))
			at += wide + 0.12


func _raise_post(m: Masonry) -> void:
	var stone := _wing.walls
	const HIGH := GaolLook.SPRING
	m.trim(Vector3(POST_WIDE, HIGH, 0.45), stone, Vector3(0, HIGH / 2.0, 0.22))
	m.trim(Vector3(POST_WIDE + 0.3, 1.1, 0.7), stone.darkened(0.3), Vector3(0, 0.55, 0.32))
	m.trim(Vector3(POST_WIDE + 0.12, 0.16, 0.55), WorldMaterial.GOLD, Vector3(0, BAND, 0.24))
	m.trim(Vector3(POST_WIDE + 0.3, 0.5, 0.7), stone.lightened(0.08), Vector3(0, HIGH - 0.15, 0.3))


func _fill_bay(m: Masonry, wide: float) -> void:
	if _chance.randf() < _broken:
		_crack(m, wide)
	match _chance.rand_weighted([1.0, 1.5, 1.0, 0.7 * (1.0 - _broken)]):
		Bay.WINDOW:
			_window(m)
		Bay.CHAINS:
			m.up_close(_chains.bind(m))
		Bay.BANNER:
			_banner(m)


## A cell behind the wall, and something in it that has not gone out.
func _window(m: Masonry) -> void:
	const MIDDLE := 3.5
	m.trim(Vector3(1.5, 1.9, 0.08), HOLLOW, Vector3(0, MIDDLE, 0.03))
	m.light(Vector3(1.4, 0.24, 0.02), DIM_EMBER, Vector3(0, MIDDLE - 0.82, 0.08))
	m.light(Vector3(1.1, 0.1, 0.03), EMBER, Vector3(0, MIDDLE - 0.88, 0.085))
	for hand: float in [-1.0, 1.0]:
		m.trim(Vector3(0.28, 2.2, 0.3), _wing.walls.lightened(0.06), Vector3(hand * 0.86, MIDDLE, 0.15))
	m.trim(Vector3(2.2, 0.3, 0.42), _wing.walls.lightened(0.1), Vector3(0, MIDDLE - 1.1, 0.2))
	m.trim(Vector3(2.2, 0.4, 0.36), _wing.walls.lightened(0.02), Vector3(0, MIDDLE + 1.12, 0.17))
	for bar in 4:
		m.trim(Vector3(0.09, 1.9, 0.09), Portcullis.IRON, Vector3((bar - 1.5) * 0.36, MIDDLE, 0.16))
	m.trim(Vector3(1.5, 0.09, 0.11), Portcullis.IRON, Vector3(0, MIDDLE + 0.1, 0.16))


func _chains(m: Masonry) -> void:
	for hand: float in [-1.0, 1.0]:
		var top := Vector3(hand * 0.55, 3.3, 0.16)
		m.trim(Vector3(0.24, 0.24, 0.2), Portcullis.IRON, top)
		var links := _chance.randi_range(4, 8)
		for link in links:
			m.trim(Vector3(0.12, 0.2, 0.05), Portcullis.IRON.lightened(0.12), top + Vector3(0, -0.2 - link * 0.16, 0.05), Vector3(0, 90.0 * (link % 2), 0))
		m.trim(Vector3(0.26, 0.12, 0.2), Portcullis.IRON.lightened(0.2), top + Vector3(0, -0.28 - links * 0.16, 0.06))


## The Crown's own, scorched along the lower end.
func _banner(m: Masonry) -> void:
	m.trim(Vector3(1.9, 0.12, 0.14), WorldMaterial.GOLD, Vector3(0, 5.5, 0.22))
	m.trim(Vector3(1.6, 2.6, 0.05), CLOTH, Vector3(0, 4.15, 0.2))
	for strip in 4:
		var long := 0.5 + 0.35 * _chance.randf()
		m.trim(Vector3(0.4, long, 0.05), CLOTH.darkened(0.45), Vector3((strip - 1.5) * 0.4, 2.85 - long / 2.0, 0.2))
	m.trim(Vector3(0.75, 0.14, 0.04), WorldMaterial.GOLD, Vector3(0, 3.95, 0.24))
	for spike in 3:
		m.trim(Vector3(0.16, 0.42, 0.04), WorldMaterial.GOLD, Vector3((spike - 1) * 0.29, 4.2 + 0.08 * (1 - absi(spike - 1)), 0.24))


## Fire behind the stones, seen where they have come apart.
func _crack(m: Masonry, wide: float) -> void:
	var at := Vector2(_chance.randf_range(-0.3, 0.3) * wide, 0.9)
	var lean := _chance.randf_range(-20.0, 20.0)
	for piece in _chance.randi_range(3, 5):
		var long := _chance.randf_range(0.45, 0.9)
		var turned := deg_to_rad(lean)
		var middle := at + Vector2(-sin(turned), cos(turned)) * long / 2.0
		m.trim(Vector3(0.34, long + 0.12, 0.06), HOLLOW, Vector3(middle.x, middle.y, 0.09), Vector3(0, 0, lean))
		m.light(Vector3(0.11, long, 0.05), EMBER, Vector3(middle.x, middle.y, 0.11), Vector3(0, 0, lean))
		at += Vector2(-sin(turned), cos(turned)) * long
		lean = -lean + _chance.randf_range(-18.0, 18.0)


## The lower part of the vault: a slope from the top of the wall to the ceiling, with a rib over each post.
func _lean_in(m: Masonry, stretch: RoomOutline.Stretch) -> void:
	const LEAN := GaolLook.LEAN
	var rise := _wing.high - GaolLook.SPRING
	var long := Vector2(LEAN, rise).length()
	var turned := Vector3(-rad_to_deg(atan2(rise, LEAN)), 0, 0)
	var middle := Vector3(0, GaolLook.SPRING + rise / 2.0, LEAN / 2.0)
	m.trim(Vector3(stretch.length, 0.3, long + 0.2), GaolLook.VAULT.darkened(0.2), middle + Vector3(0, 0.15, -0.15), turned)
	for along in stretch.posts():
		m.trim(Vector3(0.55, 0.4, long + 0.3), GaolLook.VAULT.lightened(0.12), middle + Vector3(along, -0.12, 0.12), turned)
