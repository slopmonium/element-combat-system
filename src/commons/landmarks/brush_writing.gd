class_name BrushWriting
## Capital letters and numbers painted with a broad brush, each a few strokes.

## The corners of the strokes, on a grid of three across (0 to 2) and five up (0 to 4).
const LETTERS: Dictionary[String, String] = {
	"A": "00 14 20,0.51 1.51", "B": "00 04 14 1.53 02,02 12 21 10 00", "C": "23 14 03 01 10 21", "D": "00 04 14 23 21 10 00",
	"E": "24 04 00 20,02 12", "F": "24 04 00,02 12", "G": "23 14 03 01 10 21 22 12", "H": "00 04,20 24,02 22", "I": "00 04",
	"J": "24 21 10 01", "K": "00 04,24 02 20", "L": "04 00 20", "M": "00 04 12 24 20", "N": "00 04 20 24", "O": "10 01 03 14 23 21 10",
	"P": "00 04 14 23 12 02", "Q": "10 01 03 14 23 21 10,11 20", "R": "00 04 14 23 12 02,12 20", "S": "23 14 03 21 10 01",
	"T": "04 24,14 10", "U": "04 01 10 21 24", "V": "04 10 24", "W": "04 00.5 12 20.5 24", "X": "04 20,00 24", "Y": "04 12 24,12 10", "Z": "04 24 00 20",
	"0": "10 01 03 14 23 21 10", "1": "03 14 10", "2": "03 14 23 22 00 20", "3": "03 14 23 12 21 10 01", "4": "04 01.5 21.5,1.54 1.50", "5": "24 04 02 12 21 10 00",
	"6": "24 03 01 10 21 12 02", "7": "04 24 10", "8": "12 03 14 23 12 01 10 21 12", "9": "22 12 03 14 23 22 10", ".": "0.50 0.50.5",
}
const GAP := 0.9
const ADVANCE := 2.0 + GAP
const SPACE := 1.7
const LINE := 6.2


## Written around the middle, facing +Z. [param high] is how tall a letter is.
static func paint(words: String, high: float, color: Color, seed := 1) -> PartMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	var part := PartMesh.new()
	var lines := words.to_upper().split("\n")
	for row in lines.size():
		var at := Vector2(-_width(lines[row]) / 2.0, ((lines.size() - 1) / 2.0 - row) * LINE - 2.0)
		for letter in lines[row]:
			if LETTERS.has(letter):
				_letter(part, LETTERS[letter], at + Vector2(0, chance.randf_range(-0.2, 0.2)), high / 4.0, color, chance)
			at.x += _advance(letter)
	return part


static func _width(line: String) -> float:
	var wide := 0.0
	for letter in line:
		wide += _advance(letter)
	return wide - GAP


static func _advance(letter: String) -> float:
	return SPACE if letter == " " else 1.0 + GAP if letter == "." else GAP if letter == "I" else ADVANCE


static func _letter(part: PartMesh, strokes: String, at: Vector2, size: float, color: Color, chance: RandomNumberGenerator) -> void:
	for stroke in strokes.split(","):
		var before := Vector2.INF
		for corner in stroke.split(" "):
			var point := (at + _place(corner) + Vector2(chance.randf_range(-0.09, 0.09), chance.randf_range(-0.09, 0.09))) * size
			if before != Vector2.INF:
				_dab(part, before, point, size * chance.randf_range(0.27, 0.36), color)
			before = point


## A corner is two numbers of one digit, each of which may have a half: "0.51" is 0.5 and 1.
static func _place(corner: String) -> Vector2:
	var numbers: PackedFloat32Array = []
	var index := 0
	while index < corner.length():
		var has_half := corner.substr(index + 1, 2) == ".5"
		numbers.append(float(corner[index]) + (0.5 if has_half else 0.0))
		index += 3 if has_half else 1
	return Vector2(numbers[0], numbers[1])


static func _dab(part: PartMesh, from: Vector2, to: Vector2, half: float, color: Color) -> void:
	var along := (to - from).normalized() * half
	var side := along.orthogonal()
	var first := part.vertices.size()
	for corner: Vector2 in [from - along + side, to + along + side, to + along - side, from - along - side]:
		part.vertices.append(Vector3(corner.x, corner.y, 0))
		part.normals.append(Vector3.BACK)
		part.colors.append(color)
	part.indices.append_array([first, first + 2, first + 1, first, first + 3, first + 2])
