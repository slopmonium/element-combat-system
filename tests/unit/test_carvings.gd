extends TestCase
## Statues and bones that come from tools/statues.

const MOST_TRIANGLES := 14000


func test_every_statue_has_its_script_and_its_file_and_stays_small() -> void:
	var titles := _titles()
	check(titles.size() >= 9, "%d of them" % titles.size())
	for title in titles:
		check(FileAccess.file_exists("res://tools/statues/statues/%s.py" % title), "%s has a script" % title)
		check(FileAccess.file_exists("res://art/statues/%s.blend" % title), "%s has a file to sculpt on" % title)
		var part := Carving.part(title, [Color.WHITE])
		check(part.indices.size() / 3 <= MOST_TRIANGLES, "%s has %d triangles" % [title, part.indices.size() / 3])


func test_faces_look_outward_in_a_mirror_as_well() -> void:
	for mirrored: bool in [false, true]:
		var part := Carving.part("beast_rib", [Color.WHITE], mirrored)
		var agree := 0
		for first in range(0, part.indices.size(), 3):
			var a := part.vertices[part.indices[first]]
			var face := (part.vertices[part.indices[first + 2]] - a).cross(part.vertices[part.indices[first + 1]] - a)
			agree += 1 if face.dot(part.normals[part.indices[first]]) > 0.0 else 0
		check(agree > part.indices.size() / 3 * 0.95, "%d of %d" % [agree, part.indices.size() / 3])


func test_a_statue_wears_the_colours_it_is_given() -> void:
	var part := Carving.part("king_shin", [Color.RED, Color.GREEN, Color.BLUE])
	for wanted: Color in [Color.RED, Color.GREEN, Color.BLUE]:
		check(Array(part.colors).any(func(color: Color) -> bool: return color.is_equal_approx(wanted)), "%s is there" % wanted)


func _titles() -> Array[String]:
	var titles: Array[String] = []
	for file in DirAccess.get_files_at("res://assets/statues"):
		if file.get_extension() == "glb":
			titles.append(file.get_basename())
	return titles
