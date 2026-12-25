class_name GroundBurst
extends OneShotEffect
## Dust that a blow shakes out of the ground, everywhere within a circle: tall plumes that shoot up,
## clouds that roll outward underneath, and loose stones. It runs from the middle to the edge.

const EARTH := preload("res://assets/shaders/effects/ground_burst.gdshader")
const SECONDS := 1.5
const PLUMES := 46
const CLOUDS := 54
const STONES := 40
## Plumes keep this far from the edge, as a share of the circle, because they are wide.
const MARGIN := 0.94
## Smoke that hides a body: metres around it, how large its clouds are, and how long it stays.
const SMOKE_REACH := 0.55
const SMOKE_BULK := 0.74
const SMOKE_SECONDS := 1.2
## It is already this many seconds old when it is first seen, or the body would stand there before the smoke does.
const SMOKE_LEAD := 0.14
## Dust under something light: how large its clouds are, and how long it stays.
const FALL_BULK := 0.34
const FALL_SECONDS := 0.9
## Room above the ground, for the picture's sake only.
const ROOM := 5.0

enum Kind { PLUME, CLOUD, STONE }

static var _shape: ArrayMesh


func _init(at: Vector3, reach: float) -> void:
	if _shape == null:
		_shape = _scattered()
	super(_shape, EARTH, SECONDS)
	with(&"noise", EffectFactory.NOISE).with(&"reach", reach).with(&"seconds", SECONDS).with(&"progress", 0.0)
	position = at
	custom_aabb = AABB(Vector3(-reach, -0.5, -reach) * 1.5, Vector3(reach * 3.0, ROOM, reach * 3.0))


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([EARTH])


## Smoke that hides a body for a moment, with shreds of [param color] in it.
static func of_smoke(at: Vector3, color: Color) -> GroundBurst:
	var smoke := GroundBurst.new(at, SMOKE_REACH)
	smoke.duration = SMOKE_SECONDS
	smoke.begun(SMOKE_LEAD)
	smoke.with(&"seconds", SMOKE_SECONDS).with(&"bulk", SMOKE_BULK).with(&"progress", SMOKE_LEAD / SMOKE_SECONDS)
	smoke.with(&"lit", color.lightened(0.45)).with(&"shade", color.darkened(0.45)).with(&"stone", color.darkened(0.7))
	return smoke


## A little dust under something light that drops to the ground, too low to hide it.
static func of_fall(at: Vector3, reach: float) -> GroundBurst:
	var puff := GroundBurst.new(at, reach)
	puff.duration = FALL_SECONDS
	return puff.with(&"seconds", FALL_SECONDS).with(&"bulk", FALL_BULK) as GroundBurst


## Quads that know their place in a circle of radius 1. Their colour says what they are and their luck.
static func _scattered() -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = 21
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for kind: Array in [[Kind.CLOUD, CLOUDS], [Kind.PLUME, PLUMES], [Kind.STONE, STONES]]:
		var count: int = kind[1]
		for index in count:
			# The golden angle spreads them evenly without a pattern.
			var out := sqrt((index + 0.5) / count) * MARGIN
			var around := index * 2.39996 + chance.randf() * 0.5
			var place := Vector3(cos(around) * out, 0.0, sin(around) * out)
			var luck := Color(float(kind[0]) / 2.0, chance.randf(), chance.randf(), chance.randf())
			for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				tool.set_color(luck)
				tool.set_uv(corner)
				tool.add_vertex(place)
	return tool.commit()
