class_name StarRoom
extends Node3D
## The inside of the star: a dark round room with a small town in the middle.

signal entered
signal lamp_put_out

const RADIUS := TownPlan.STAR_RADIUS - 0.3
const FLOOR := -2.0 # below the star's middle
## Height of the round stand in the middle.
const TABLE := FLOOR + 0.62
const DOOR_WIDE := 1.24

var little_town: LittleTarry

var _glow: OmniLight3D


## Everything in it is made when the door opens: nobody sees it before.
func furnish(town: Node3D) -> void:
	add_child(Structure.fixed("tarry_star_room", _raise, _dark()))
	little_town = LittleTarry.new()
	little_town.position = Vector3(0, TABLE + 0.32, 0.2)
	little_town.lamp_put_out.connect(lamp_put_out.emit)
	add_child(little_town)
	little_town.build(town)
	_glow = OmniLight3D.new()
	_glow.light_color = Color(1.0, 0.78, 0.5)
	_glow.light_energy = 7.0
	_glow.omni_range = 8.0
	_glow.position = Vector3(0, 1.6, 0)
	add_child(_glow)
	_watch_the_door()


## Lets the glow over the little town go out too, but for a trace. Awaitable.
func darken(seconds: float) -> void:
	await create_tween().tween_property(_glow, ^"light_energy", 0.3, seconds).finished


func _watch_the_door() -> void:
	var inside := Area3D.new()
	inside.collision_layer = 0
	inside.collision_mask = Actor.ACTOR_LAYER
	var ball := SphereShape3D.new()
	ball.radius = RADIUS - 1.6
	var collider := CollisionShape3D.new()
	collider.shape = ball
	inside.add_child(collider)
	inside.body_entered.connect(func(_body: Node3D) -> void: entered.emit(), CONNECT_ONE_SHOT)
	add_child(inside)


func _raise(m: Masonry) -> void:
	_shell(m)
	# A floor of night, and a low round stand for the town.
	var floor_shape := PartMesh.new().loft([[FLOOR - 0.3, 0.01, 0.01], [FLOOR - 0.3, RADIUS, RADIUS], [FLOOR, RADIUS, RADIUS], [FLOOR, 0.01, 0.01]], Color("1c1a40"), 40)
	m.shape(floor_shape)
	m.solid(floor_shape)
	var stand := PartMesh.new().loft([[FLOOR, 2.5, 2.5], [TABLE - 0.2, 2.6, 2.6], [TABLE - 0.12, 3.0, 3.0], [TABLE, 3.0, 3.0], [TABLE, 0.01, 0.01]], Color("2c2a58"), 40)
	m.shape(stand)
	m.solid(PartMesh.new().loft([[FLOOR, 2.9, 2.9], [TABLE + 1.4, 2.9, 2.9], [TABLE + 1.4, 0.01, 0.01]], Color.WHITE, 20))
	# A path through the doorway.
	m.block(Vector3(DOOR_WIDE, 0.2, 1.8), TarryPaint.BOARD, Vector3(0, FLOOR - 0.1, RADIUS))
	_stars(m)


## The wall, seen from within, open where the door is.
func _shell(m: Masonry) -> void:
	const AROUND := 48
	const RINGS := 22
	var wall := PartMesh.new()
	for ring in RINGS + 1:
		var tilt := PI * ring / RINGS
		for step in AROUND:
			var turn := TAU * step / AROUND
			var way := Vector3(sin(tilt) * sin(turn), cos(tilt), sin(tilt) * cos(turn))
			wall.vertices.append(way * RADIUS)
			wall.normals.append(-way)
			wall.colors.append(Color("191738").lerp(Color("2b2760"), 0.5 + 0.5 * way.y))
	for ring in RINGS:
		for step in AROUND:
			var a := ring * AROUND + step
			var b := ring * AROUND + (step + 1) % AROUND
			var middle := (wall.vertices[a] + wall.vertices[b + AROUND]) / 2.0
			if middle.z > 0.0 and absf(middle.x) < 1.0 and middle.y > FLOOR - 0.5 and middle.y < 0.7:
				continue
			wall.indices.append_array([a, a + AROUND, b, b, a + AROUND, b + AROUND])
	m.shape(wall)
	m.solid(wall)
	# Closes what the wall leaves open beside and above the doorway.
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(1.1, 3.6, 0.12), Color("201d46"), Vector3(side * (DOOR_WIDE / 2.0 + 0.55), FLOOR + 1.5, RADIUS - 0.35))
	m.block(Vector3(DOOR_WIDE + 0.1, 1.4, 0.12), Color("201d46"), Vector3(0, FLOOR + 2.3 + 0.7, RADIUS - 0.35))


func _stars(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 44
	for star in 170:
		var way := Vector3(chance.randfn(), absf(chance.randfn()) - 0.1, chance.randfn()).normalized()
		if way.z > 0.85 and way.y < 0.25:
			continue
		m.glow.merge(PartMesh.new().box(Vector3.ONE * chance.randf_range(0.02, 0.07), Color("c9d4ff").lerp(TarryPaint.WINDOW_LIGHT, chance.randf()), Vector3.ZERO, Vector3(45, 45, 0)), Transform3D(Basis.IDENTITY, way * (RADIUS - 0.12)))


static func _dark() -> Material:
	return TarryMaterial.built()
