class_name Woods
extends Node3D
## All groves of the Commons, in the colours of the lands they stand in.

var _groves: Array[Grove] = []


func plant(lands: Array[LandDefinition]) -> void:
	var bark := WorldMaterial.bark()
	_add("commons_court_trees", GrovePlan.around_court(), Vector3.UP * CommonsPlan.RISE, Canopy.material(BlossomTree.SHADE, BlossomTree.BRIGHT), bark)
	for land in lands:
		var leaves := Canopy.material(land.leaf_shade, land.leaf_bright)
		var middles := GrovePlan.groves(land)
		for index in middles.size():
			var at := middles[index]
			_add("commons_grove_%d_%d" % [land.emblem, index], GrovePlan.trees(at, land), Vector3(at.x, CommonsRelief.height(at), at.y), leaves, bark)


func show_distance(distance: GraphicsQuality.ViewDistance) -> void:
	for grove in _groves:
		grove.show_distance(distance)


func _add(title: String, trees: Array[Vector4], at: Vector3, leaves: Material, bark: Material) -> void:
	var grove := Grove.new(title, trees, leaves, bark)
	grove.position = at
	add_child(grove)
	_groves.append(grove)
