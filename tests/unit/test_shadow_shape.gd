extends TestCase
## Everybody throws the shadow of a simpler copy, on the same joints.

const PLAIN := preload("res://scenes/figure_visual.tscn")


func test_only_simple_copies_throw_shadows() -> void:
	for definition in Cast.everyone():
		var visual: ActorVisual = (definition.visual if definition.visual else PLAIN).instantiate()
		visual.configure(definition, Color.WHITE)
		var seen := 0
		var thrown := 0
		for shape: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
			if shape is GroundShade: # lies on the ground
				continue
			if shape.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				thrown += _triangles(shape)
				check(shape.get_node(shape.skeleton) is Skeleton3D, "%s: its shadow moves along" % definition.id)
				check(shape.skin != null, "%s: with the same joints" % definition.id)
			else:
				seen += _triangles(shape)
				check_equal(shape.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s: %s throws none itself" % [definition.id, shape.name])
		check(thrown > 100, "%s throws a shadow" % definition.id)
		check(thrown < seen * 0.55, "%s: %d triangles for the shadow of %d" % [definition.id, thrown, seen])
		visual.free()


func test_a_shadow_is_as_large_as_its_body() -> void:
	for look in Cast.figures():
		FigureBuilder.prepare(look)
		var body: AABB = FigureBuilder._meshes[look].get_aabb()
		var shadow := ShadowShape.of(FigureBuilder._meshes[look], FigureBuilder._title(look)).get_aabb()
		check(body.grow(0.01).encloses(shadow), "not larger")
		check((body.size - shadow.size).length() < 0.1, "nothing missing at the edges: %s of %s" % [shadow.size, body.size])


func _triangles(shape: MeshInstance3D) -> int:
	return (shape.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
