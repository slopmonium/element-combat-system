extends TestCase
## Figures have the same colours in both renderers only if every colour goes through
## assets/shaders/figure/paint.gdshaderinc. A headless test cannot see them, so it reads the shaders.

const SHADERS := "res://assets/shaders/figure"


func test_figures_are_painted_alike_in_both_renderers() -> void:
	for path in ResourceLoader.list_directory(SHADERS):
		if path.ends_with(".gdshader"):
			var code := (load(SHADERS.path_join(path)) as Shader).code
			for output in _found("(?:ALBEDO|EMISSION)\\s*=\\s*(.*);", code):
				check(output.begins_with("deepened("), "%s hands over %s without deepened()" % [path, output])
			for title in _found("uniform vec4 (\\w+) : source_color", code):
				check_equal(_found("\\b(%s)\\." % title, code).size(), _found("chosen\\((%s)\\.rgb\\)|\\b%s\\.a" % [title, title], code).size(), "%s: %s only through chosen()" % [path, title])


func _found(pattern: String, code: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for found in RegEx.create_from_string(pattern).search_all(code):
		result.append(found.get_string(1))
	return result
