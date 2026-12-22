class_name Wind
## The air over the island. wind.gdshaderinc has the same breeze for shaders, so grass,
## leaves, banners and capes move together. Explosions push the air too.

## Which way the breeze blows, and how fast gusts travel, in metres a second.
const TOWARD := Vector3(0.87, 0.0, 0.49)
const GUST_SPEED := 7.0
## How long the air stays in motion after an explosion, how far it reaches for its strength,
## and how fast it spreads.
const BLAST_SECONDS := 0.55
const BLAST_REACH := 7.0
const BLAST_SPEED := 30.0

static var _seconds := 0.0
## 1 while the air moves by itself.
static var _life := 1.0
static var _blasts: Array[Vector4] = [] # a place, and when
static var _strengths: PackedFloat32Array = []


## Call once a frame.
static func advance(delta: float) -> void:
	_seconds += delta


## Stops the air in the middle of a gust that spread from [param from]. What is rooted stays
## bent, and whoever moves meets still air. With a [param firmness] of 0 it blows again.
static func hold(from: Vector3, firmness := 1.0) -> void:
	_life = 1.0 - firmness
	RenderingServer.global_shader_parameter_set(&"held_gust", Vector4(from.x, from.y, from.z, firmness))


static func now() -> float:
	return _seconds


## Direction times strength at a place. Strength is about 1 in an ordinary gust.
static func at(place: Vector3) -> Vector3:
	return TOWARD * gust(place, _seconds) * _life + _blast(place)


## Pushes the air away from a place. 1 is a heavy blow.
static func blast(from: Vector3, strength: float) -> void:
	while not _blasts.is_empty() and _seconds - _blasts[0].w > BLAST_SECONDS * 2.0:
		_blasts.remove_at(0)
		_strengths.remove_at(0)
	_blasts.append(Vector4(from.x, from.y, from.z, _seconds))
	_strengths.append(strength)


## From about 0.15 in a lull to 1.3 in a strong gust.
static func gust(place: Vector3, seconds: float) -> float:
	var along := place.dot(TOWARD) - seconds * GUST_SPEED
	var across := place.dot(Vector3(-TOWARD.z, 0.0, TOWARD.x))
	return 0.6 + 0.35 * sin(along * 0.11 + sin(across * 0.09) * 1.4) + 0.22 * sin(along * 0.29 + across * 0.13) + 0.10 * sin(along * 0.83 - across * 0.31)


static func _blast(place: Vector3) -> Vector3:
	var push := Vector3.ZERO
	for index in _blasts.size():
		var from := _blasts[index]
		var away := place - Vector3(from.x, from.y, from.z)
		var distance := maxf(away.length(), 0.5)
		var since := _seconds - from.w - distance / BLAST_SPEED
		if since > 0.0 and since < BLAST_SECONDS:
			var fading := pow(1.0 - since / BLAST_SECONDS, 2.0) / (1.0 + pow(distance / BLAST_REACH, 2.0))
			push += (away / distance + Vector3.UP * 0.25) * _strengths[index] * 9.0 * fading
	return push
