class_name Banner
extends Skeleton3D
## A long cloth hanging from a bar, moved by the wind. Its top edge is at its origin and it
## faces +Z, with a wall behind it.

const BAR := &"bar"
const CLOTH := &"cloth"
const COLUMNS := 4
const ROWS := 5
const WIND_CAUGHT := 0.30
const THICKNESS := 0.03
## Squares of the mesh, across and down.
const GRID := Vector2i(9, 18)

var _breezes: Array[SwaySimulator] = [] # one for each column, so that gusts roll across
var _spots: PackedVector3Array = []


## [param wall_gap] is how far behind it the wall is, in metres.
func _init(size: Vector2, material: Material, wall_gap: float) -> void:
	var sheet := FlatSheet.new(CLOTH, BAR, size.x * 0.92, size.y, COLUMNS, ROWS)
	sheet.stiffness = 0.12
	sheet.gravity = 0.95
	sheet.drag = 0.13
	sheet.thickness = THICKNESS
	add_bone(BAR)
	for column in COLUMNS:
		_add_joints(sheet, column)
		var breeze := SwaySimulator.new()
		add_child(breeze)
		breeze.hang(sheet, column, 1.0, [_wall_for(breeze, wall_gap)])
		_breezes.append(breeze)
		_spots.append(sheet.place(column, ROWS / 2))
	var cloth := MeshInstance3D.new()
	cloth.mesh = ReadyMade.take("banner_%.1f_%.1f" % [size.x, size.y], _woven.bind(sheet, size))
	cloth.material_override = material
	cloth.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	add_child(cloth)
	cloth.skin = create_skin_from_rest_transforms()
	cloth.skeleton = NodePath("..")
	add_child(_rest_out_of_sight(size))


func _process(delta: float) -> void:
	for column in COLUMNS:
		_breezes[column].blow(Wind.at(global_transform * _spots[column]) * WIND_CAUGHT, delta)


func _add_joints(sheet: SwaySheet, column: int) -> void:
	var parent := find_bone(BAR)
	var before := Vector3.ZERO
	for row in ROWS:
		var bone := add_bone(sheet.joint(column, row))
		var at := sheet.place(column, row)
		set_bone_parent(bone, parent)
		set_bone_rest(bone, Transform3D(Basis.IDENTITY, at - before))
		set_bone_pose_position(bone, at - before)
		parent = bone
		before = at


func _wall_for(breeze: SwaySimulator, gap: float) -> SpringBoneCollisionPlane3D:
	var wall := SpringBoneCollisionPlane3D.new()
	wall.name = "Wall"
	breeze.add_child(wall)
	wall.bone_name = BAR
	wall.rotation_offset = Quaternion(Vector3.RIGHT, PI / 2.0) # its upper side faces +Z
	wall.position_offset = Vector3(0, 0, -gap)
	return wall


## Stops the simulation while no camera sees the banner.
func _rest_out_of_sight(size: Vector2) -> VisibleOnScreenEnabler3D:
	var sight := VisibleOnScreenEnabler3D.new()
	sight.aabb = AABB(Vector3(-size.x, -size.y, -size.y * 0.5), Vector3(size.x * 2.0, size.y * 1.2, size.y))
	return sight


func _woven(sheet: SwaySheet, size: Vector2) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in GRID.y + 1:
		for column in GRID.x + 1:
			var share := Vector2(float(column) / GRID.x, float(row) / GRID.y)
			var at := Vector3((share.x - 0.5) * size.x, -share.y * size.y, 0)
			_follow(tool, sheet.weigh(at))
			tool.set_normal(Vector3.BACK)
			tool.set_uv(share)
			tool.add_vertex(at)
	for row in GRID.y:
		for column in GRID.x:
			var corner := row * (GRID.x + 1) + column
			var below := corner + GRID.x + 1
			for index: int in [corner, corner + 1, below, corner + 1, below + 1, below]:
				tool.add_index(index)
	return tool.commit()


func _follow(tool: SurfaceTool, shares: Dictionary) -> void:
	var bones: PackedInt32Array = []
	var weights: PackedFloat32Array = []
	for joint: StringName in shares:
		bones.append(find_bone(joint))
		weights.append(shares[joint])
	bones.resize(4)
	weights.resize(4)
	tool.set_bones(bones)
	tool.set_weights(weights)
