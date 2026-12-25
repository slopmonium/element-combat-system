class_name HarrierNest
extends CommonsStonework
## A stack of rocks taller than a house on the open downs, with a nest on top that is much too large.

const LAND := Emblem.Id.SWIFT
## Across and out in its land.
const AT := Vector2(-42, 132)
## The rocks from below: how wide and tall each is, where its middle is, and how far it is turned.
const STACK: Array[Array] = [[Vector3(4.0, 2.6, 3.7), Vector3(0, 0.7, 0), 0.3], [Vector3(2.9, 2.4, 2.7), Vector3(0.25, 2.6, -0.1), 1.4], [Vector3(2.1, 2.0, 2.0), Vector3(-0.05, 4.2, 0.1), 2.7]]
const RIM := 5.05
const RADIUS := 1.45
const TWIGS := 110
const TWIG: Array[Color] = [Color("8b6a55"), Color("6d5150"), Color("a58a6a")]
const EGG := Color("dfe6e4")


func _raise(m: Masonry) -> void:
	at_spot(m, LAND, AT.x, AT.y, func() -> void:
		for index in STACK.size():
			var rock := STACK[index]
			m.at(rock[1], rad_to_deg(rock[2]), func() -> void: Boulder.raise(m, Vector3.ZERO, rock[0], 90 + index, WorldMaterial.WORN.lerp(WorldMaterial.DEEP, index * 0.3), true))
		m.at(Vector3.UP * RIM, 0.0, _nest.bind(m))
		m.up_close(_droppings.bind(m)))


## Branches laid around and around, higher at the rim, and three eggs.
func _nest(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 12
	for index in TWIGS:
		var angle := chance.randf() * TAU
		var high := chance.randf()
		var out := RADIUS * lerpf(0.72, 1.08, high) + chance.randfn(0.0, 0.06)
		var at := Vector3(cos(angle) * out, lerpf(-0.1, 0.5, high), sin(angle) * out)
		var way := Vector3(-sin(angle), chance.randfn(0.0, 0.16), cos(angle)).rotated(Vector3.UP, chance.randfn(0.0, 0.35)) * chance.randf_range(0.35, 0.8)
		m.shape(PartMesh.new().sweep([at - way, at + way], [0.045, 0.02], TWIG[index % TWIG.size()], Vector3.UP, 0.8, 4))
	m.trim(Vector3(1.9, 0.1, 1.9), TWIG[1], Vector3(0, -0.02, 0))
	for egg: Vector2 in [Vector2(-0.2, 0.1), Vector2(0.18, 0.2), Vector2(0.02, -0.22)]:
		m.shape(PartMesh.new().ball(0.17, EGG, Vector3(egg.x, 0.2, egg.y)))


## What fell out of the nest.
func _droppings(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 31
	for index in 16:
		var beside := Vector2.from_angle(chance.randf() * TAU) * chance.randf_range(2.3, 4.6)
		var at := Vector3(beside.x, _drop(beside) + 0.04, beside.y)
		var way := Vector3.RIGHT.rotated(Vector3.UP, chance.randf() * TAU) * chance.randf_range(0.25, 0.6)
		m.shape(PartMesh.new().sweep([at - way, at + way], [0.035, 0.015], TWIG[index % TWIG.size()], Vector3.UP, 0.8, 4))


## How much the ground there differs from that under the rocks.
static func _drop(beside: Vector2) -> float:
	return on_ground(CommonsPlan.spot(LAND, AT.x + beside.x, AT.y - beside.y)).y - on_ground(CommonsPlan.spot(LAND, AT.x, AT.y)).y
