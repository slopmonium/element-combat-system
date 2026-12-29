class_name Woods
extends Node3D
## All groves of the Commons, in the colours of the lands they stand in.

var _groves: Array[Grove] = []
var _distant: Array[DistantTrees] = []


func plant(lands: Array[LandDefinition]) -> void:
	_plant("commons_court_trees", {"commons_court_trees": Vector3.UP * CommonsPlan.RISE}, func(_at: Vector3) -> Array[Vector4]: return GrovePlan.around_court(), BlossomTree.SHADE, BlossomTree.BRIGHT)
	for land in lands:
		var middles := GrovePlan.groves(land)
		var places: Dictionary[String, Vector3] = {}
		for index in middles.size():
			places["commons_grove_%d_%d" % [land.emblem, index]] = Vector3(middles[index].x, CommonsRelief.height(middles[index]), middles[index].y)
		_plant("commons_woods_%d" % land.emblem, places, func(at: Vector3) -> Array[Vector4]: return GrovePlan.trees(Vector2(at.x, at.z), land), land.leaf_shade, land.leaf_bright)


func show_distance(distance: GraphicsQuality.ViewDistance) -> void:
	for grove in _groves:
		grove.show_distance(distance)
	for trees in _distant:
		trees.show_distance(distance)


## Groves that share their colours. [param places] are their middles by their titles, and
## [param trees] says for a middle which trees stand around it.
func _plant(title: String, places: Dictionary[String, Vector3], trees: Callable, shade: Color, bright: Color) -> void:
	var leaves := Canopy.material(shade, bright)
	var bark := WorldMaterial.bark()
	var copses: Dictionary[Vector3, Copse] = {}
	for grove_title in places:
		var at := places[grove_title]
		copses[at] = Copse.new(grove_title.hash(), trees.call(at))
		var grove := Grove.new(grove_title, copses[at], leaves, bark)
		grove.position = at
		add_child(grove)
		_groves.append(grove)
	var distant := DistantTrees.new(title + "_far", copses, Canopy.material(shade, bright), WorldMaterial.bark())
	add_child(distant)
	_distant.append(distant)
