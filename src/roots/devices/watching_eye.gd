class_name WatchingEye
extends RoomDevice
## An eye on a post that looks around. Whoever stays in its sight for a moment is burnt by it, on
## whichever side they are. Pillars hide from it, and a blow makes it close for a while.

const HIGH := 3.0
const REACH := 9.5
const HALF_SIGHT := deg_to_rad(15.0)
const TURN := deg_to_rad(36.0)
const RAYS := 11
## How long one may be seen, how much a stare hurts, and how long the eye recovers.
const PATIENCE := 0.7
const SHARE := 0.1
const REST := 1.2
const SHUT := 6.0
const STONE := Color("6f6879")
const BRASS := Color("b08d57")
const CALM := Color("ffd84a")
const ANGRY := Color("ff5a7a")

signal stared(at: Vector3)

static var _column: ArrayMesh
static var _socket: ArrayMesh

var is_shut := false

var _skin := GlowSkin.new(CALM, 1.2)
var _beam := EyeBeam.new(Vector3.UP * HIGH)
var _ball := Node3D.new()
var _strikable := Strikable.new(Strikable.Stuff.WOOD, 1.1)
var _yaw := 0.0
var _seen_for: Dictionary[Combatant, float] = {}
var _rest := 0.0
var _shut_left := 0.0
var _reaches: PackedFloat32Array = []


## Begins looking toward [param degrees].
func _init(degrees: float) -> void:
	_yaw = deg_to_rad(degrees)
	if _column == null:
		_column = _turned()
		_socket = _lidded()
	add_child(seen(_column, WorldMaterial.stone(0.0)))
	_ball.position.y = HIGH
	_ball.add_child(seen(_socket, WorldMaterial.stone(0.0)))
	_ball.add_child(seen(PartMesh.new().ball(0.3, Color.WHITE, Vector3(0, 0, -0.3), Vector3(1, 1, 0.8)).mesh(), _skin.material))
	add_child(_ball)
	add_child(_beam)
	_strikable.position.y = 1.2
	_strikable.struck.connect(func(_hit: HitDefinition) -> void: shut())
	add_child(_strikable)
	_add_post()
	_reaches.resize(RAYS)


func host(in_battle: Battle, for_team: Team) -> void:
	super(in_battle, for_team)
	_strikable.watch(in_battle)


func shut() -> void:
	if not is_shut:
		tell(Deed.BLINK)
	is_shut = true
	_shut_left = SHUT
	_seen_for.clear()
	_beam.hide()
	_ball.scale.y = 0.35
	_skin.turn(0.1, self)


func _physics_process(delta: float) -> void:
	if is_shut:
		_shut_left -= delta
		if _shut_left <= 0.0:
			_open()
		return
	_yaw = wrapf(_yaw + TURN * delta * (0.4 if _has_somebody() else 1.0), -PI, PI)
	_ball.rotation.y = -_yaw
	_look()
	_rest = maxf(_rest - delta, 0.0)
	_watch(delta)


## Whether that place, measured from here, is in sight.
func sees(at: Vector3) -> bool:
	var away := Vector2(at.x, at.z)
	var angle := angle_difference(_yaw, atan2(at.x, -at.z))
	if absf(angle) > HALF_SIGHT or at.y > 2.5 or at.y < -0.5:
		return false
	return away.length() <= _reaches[clampi(roundi((angle / HALF_SIGHT + 1.0) * 0.5 * (RAYS - 1)), 0, RAYS - 1)]


func _watch(delta: float) -> void:
	var before := _seen_for
	_seen_for = {}
	for who in battle.registry.all():
		if who.on_field and who.is_alive() and sees(to_local(who.position)):
			_seen_for[who] = before.get(who, 0.0) + delta
	_skin.tint(ANGRY if _has_somebody() else CALM)
	if _rest > 0.0:
		return
	for who in _seen_for:
		if _seen_for[who] >= PATIENCE:
			_rest = REST
			_seen_for[who] = 0.0
			if Trap.hurt(battle, who, SHARE):
				happened.emit(Deed.STARE, who.heart)
				stared.emit(who.heart)
			return


func _has_somebody() -> bool:
	return not _seen_for.is_empty()


func _open() -> void:
	is_shut = false
	_ball.scale.y = 1.0
	_beam.show()
	_skin.turn(1.2, self)


## Finds out how far it sees, and has exactly that shown.
func _look() -> void:
	var space := get_world_3d().direct_space_state
	var ways: PackedVector3Array = []
	for index in RAYS:
		var way := Vector3.FORWARD.rotated(Vector3.UP, -(_yaw + HALF_SIGHT * (2.0 * index / (RAYS - 1) - 1.0)))
		var from := global_position + Vector3.UP * 1.1
		var found := space.intersect_ray(PhysicsRayQueryParameters3D.create(from + global_basis * way * 0.6, from + global_basis * way * REACH, Ground.OPAQUE))
		_reaches[index] = from.distance_to(found.position) if found else REACH
		ways.append(way * _reaches[index])
	_beam.show_gaze(ways, ANGRY if _has_somebody() else CALM)


## Nobody walks through the post.
func _add_post() -> void:
	var shape := CylinderShape3D.new()
	shape.radius = 0.42
	shape.height = HIGH
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = HIGH / 2.0
	var post := StaticBody3D.new()
	post.collision_layer = Ground.SOLID
	post.collision_mask = 0
	post.add_child(collider)
	add_child(post)


## A post like the leg of a table, on a step.
static func _turned() -> ArrayMesh:
	var part := PartMesh.new().cone(0.62, 0.7, 0.24, STONE.darkened(0.3), Vector3.UP * 0.12).cone(0.24, 0.42, HIGH - 0.6, STONE, Vector3.UP * (HIGH - 0.36) / 2.0)
	for ring: Vector2 in [Vector2(0.34, 0.45), Vector2(1.3, 0.38), Vector2(2.35, 0.36)]:
		part.cone(ring.y, ring.y, 0.12, BRASS, Vector3.UP * ring.x)
	return part.mesh()


## An eyeball between two lids, held by a ring of brass. It looks along -Z.
static func _lidded() -> ArrayMesh:
	var part := PartMesh.new().ball(0.48, Color("cfc6d6"), Vector3.ZERO)
	for side: float in [-1.0, 1.0]:
		part.ball(0.56, STONE.darkened(0.12), Vector3(0, side * 0.2, 0.05), Vector3(1.0, 0.72, 1.0))
	for lash in 5:
		part.box(Vector3(0.05, 0.3, 0.05), BRASS, Vector3((lash - 2) * 0.2, 0.62 - 0.05 * absi(lash - 2), -0.12), Vector3(-24, 0, (2 - lash) * 14.0))
	return part.mesh()
