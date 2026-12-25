class_name GreatCrown
extends Node3D
## The blossom of the hearth tree: a cloud as wide as a grove. From afar it is made of fewer
## and larger clumps.

## Around the ends of the boughs, in the measures of the tree: centre and radius.
const MASSES: Array[Vector4] = [
	Vector4(3.4, 33.5, 11.6, 6.4), Vector4(12.8, 31.0, 3.2, 6.6), Vector4(7.6, 34.0, -8.6, 6.2), Vector4(-4.6, 31.5, -11.8, 6.6),
	Vector4(-11.2, 34.5, -1.6, 6.3), Vector4(-9.0, 32.0, 9.8, 6.6), Vector4(3.4, 38.5, 3.4, 6.8), Vector4(-3.8, 39.0, -3.2, 6.6),
]
const CLUMPS := 190
const SIZE := 2.9
const FAR_CLUMPS := 56
const FAR_SIZE := 5.2
## How far one leans in the wind, for each metre above the ground.
const GIVE := 0.006
const REACH: PackedFloat32Array = [62.0, 84.0, 125.0]
const MARGIN := 3.0
const SHADE := Color(0.72, 0.30, 0.46)
const BRIGHT := Color(1.0, 0.80, 0.76)

var _near: MultiMeshInstance3D
var _far: MultiMeshInstance3D


func _ready() -> void:
	transform = HearthTree.place()
	var leaves := Canopy.material(SHADE, BRIGHT)
	_near = _hang("great_crown_near", CLUMPS, SIZE, leaves)
	_far = _hang("great_crown_far", FAR_CLUMPS, FAR_SIZE, leaves)
	_far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func show_distance(distance: GraphicsQuality.ViewDistance) -> void:
	_near.visibility_range_end = REACH[distance]
	_near.visibility_range_end_margin = MARGIN
	_far.visibility_range_begin = REACH[distance]
	_far.visibility_range_begin_margin = MARGIN


func _hang(title: String, clumps: int, size: float, leaves: Material) -> MultiMeshInstance3D:
	var canopy := Canopy.show(ReadyMade.take(title, func() -> MultiMesh:
		var chance := RandomNumberGenerator.new()
		chance.seed = 12
		var crowd := Canopy.crowd()
		Canopy.clothe(MASSES, clumps, chance, func(at: Vector3, wide: float, outward: Vector3, light: float) -> void:
			Canopy.add(crowd, at, wide, outward, light, GIVE * at.y), size)
		return crowd.gather()), leaves)
	canopy.custom_aabb = AABB(Vector3(-24, 20, -24), Vector3(48, 30, 48)) # both change at the same distance
	add_child(canopy)
	return canopy
