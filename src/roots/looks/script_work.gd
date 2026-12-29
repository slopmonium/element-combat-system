class_name ScriptWork
## Handwriting that nobody can read any more, with words struck out here and there. All of it is flat,
## stands upright and looks toward +Z.

## How wide a letter is, as a share of its height, and what is left out between two words.
const LETTER := 0.5
const SPACE := 0.55
const LEAN := 0.16


## Lines around the middle of a rectangle. [param struck] is how many of the words are struck out.
static func lines(size: Vector2, count: int, chance: RandomNumberGenerator, struck := 0.12) -> PartMesh:
	var part := PartMesh.new()
	var apart := size.y / count
	var high := apart * 0.62
	for line in count:
		var long := size.x * (chance.randf_range(0.55, 0.95) if line == count - 1 else 1.0)
		_line(part, Vector2(-size.x / 2.0, size.y / 2.0 - (line + 0.85) * apart), long, high, chance, struck)
	return part


## Around a circle in the XZ plane, looking up, to be read from its middle.
static func ring(radius: float, high: float, chance: RandomNumberGenerator) -> PartMesh:
	var flat := PartMesh.new()
	_line(flat, Vector2.ZERO, TAU * radius, high, chance, 0.0)
	for index in flat.vertices.size():
		var at := flat.vertices[index]
		var angle := at.x / radius
		flat.vertices[index] = Vector3(sin(angle), 0, -cos(angle)) * (radius + at.y)
		flat.normals[index] = Vector3.UP
	return flat


static func _line(part: PartMesh, from: Vector2, long: float, high: float, chance: RandomNumberGenerator, struck: float) -> void:
	var at := from
	while at.x < from.x + long - high:
		var letters := mini(chance.randi_range(2, 7), floori((from.x + long - at.x) / (high * LETTER)))
		var wide := letters * high * LETTER
		if chance.randf() < struck:
			stroke(part, at + Vector2(0, high * 0.42), at + Vector2(wide, high * 0.42), high * 0.34)
		else:
			for letter in letters:
				_letter(part, at + Vector2(letter * high * LETTER, 0), high, chance)
		at.x += wide + high * SPACE


## A stem, and mostly something on it.
static func _letter(part: PartMesh, at: Vector2, high: float, chance: RandomNumberGenerator) -> void:
	var tall := high * (1.0 if chance.randf() < 0.3 else 0.62)
	var thick := high * 0.055
	stroke(part, at, at + Vector2(tall * LEAN, tall), thick)
	var kind := chance.randi() % 4
	if kind != 0:
		var from := at + Vector2(0, tall * [0.0, 0.05, 0.5, 0.95][kind])
		stroke(part, from, from + Vector2(high * LETTER * 0.72, high * chance.randf_range(-0.08, 0.2)), thick * 0.8)


## [param half] is half as wide as the stroke.
static func stroke(part: PartMesh, from: Vector2, to: Vector2, half: float) -> void:
	var side := (to - from).normalized().orthogonal() * half
	face(part, [from + side, to + side, to - side, from - side])


## Any four corners, one after another.
static func face(part: PartMesh, corners: Array[Vector2], tone := Color.WHITE) -> void:
	var first := part.vertices.size()
	for corner in corners:
		part.vertices.append(Vector3(corner.x, corner.y, 0))
		part.normals.append(Vector3.BACK)
		part.colors.append(tone)
	# Whichever way around they are given, they look toward +Z.
	var turns := (corners[1] - corners[0]).cross(corners[2] - corners[0]) > 0.0
	part.indices.append_array([first, first + 2, first + 1, first, first + 3, first + 2] if turns else [first, first + 1, first + 2, first, first + 2, first + 3])
