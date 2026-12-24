class_name CommonsLand
extends StaticBody3D
## The ground of the Commons, and the rock it floats on.

## How long tiles keep their full shape, for each GraphicsQuality.ViewDistance.
const PATIENCE: PackedFloat32Array = [0.35, 0.7, 1.6]

var _grid: HeightGrid
var _tiles: Array[MeshInstance3D] = []


func raise(growth: CommonsGrowth) -> void:
	_grid = ReadyMade.take("commons_grid", HeightGrid.measure.bind(growth))
	collision_layer = Stonework.LAYERS
	collision_mask = 0
	var turf := WorldMaterial.turf()
	for mesh in (ReadyMade.take("commons_tiles", func() -> Resource: return GroundTiles.cut(_grid)) as MeshCells).meshes:
		_tiles.append(_show(mesh, turf))
	_show(ReadyMade.take("commons_rock", CommonsPlan.shape().rock), WorldMaterial.cliff(0.5, 16.0))
	var collider := CollisionShape3D.new()
	collider.shape = ReadyMade.take("commons_solid", _grid.solid)
	collider.scale = Vector3(HeightGrid.CELL, 1.0, HeightGrid.CELL)
	add_child(collider)


func show_distance(distance: GraphicsQuality.ViewDistance) -> void:
	for tile in _tiles:
		tile.lod_bias = PATIENCE[distance]


func pasture_ground() -> PastureGround:
	var from := HeightGrid.FROM
	var wide := HeightGrid.CELL * HeightGrid.SIDE
	var ground := PastureGround.new()
	ground.lie = ImageTexture.create_from_image(_grid.lie())
	ground.lie_from = Vector3(from, from, HeightGrid.CELL)
	ground.growth = ImageTexture.create_from_image(HeightGrid.picture(_grid.plants))
	ground.growth_from = Vector4(from - HeightGrid.CELL / 2.0, from - HeightGrid.CELL / 2.0, wide, wide) # corners are in the middle of its points
	ground.tints = ImageTexture.create_from_image(HeightGrid.picture(_grid.tints))
	ground.grass = WorldMaterial.grass
	return ground


func _show(mesh: Mesh, material: Material) -> MeshInstance3D:
	var seen := MeshInstance3D.new()
	seen.mesh = mesh
	seen.material_override = material
	seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(seen)
	return seen
