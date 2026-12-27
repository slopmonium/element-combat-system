class_name Lattice
extends StaticBody3D
## The iron bars that divide a room. Nobody gets through, but one sees what lies behind, and so does
## the camera. Each piece joins whatever solid stands beside it.

const HIGH := 4.4
const THICK := 0.3
const APART := 0.42
const BAR := 0.12
const RAILS: Array[float] = [0.35, 2.3, 4.1]
## What a bar joins.
const NEIGHBOURS := RoomPlan.LATTICE + RoomPlan.PILLAR + RoomPlan.WALL + RoomPlan.ROCK + GateWorks.GATES

var _title: String
var _plan: RoomPlan


func _init(title: String, plan: RoomPlan) -> void:
	_title = title
	_plan = plan
	collision_layer = Ground.SOLID | Barrier.LAYER # the camera looks through it
	collision_mask = 0


func _ready() -> void:
	Stonework.show(self, _title + "_lattice", Stonework.once(_forge), WorldMaterial.bars())
	for tile in _plan.tiles_of(RoomPlan.LATTICE):
		for arm in _arms(tile):
			var box := BoxShape3D.new()
			box.size = Vector3(RootsPlan.TILE / 2.0 + THICK / 2.0, HIGH, THICK)
			var collider := CollisionShape3D.new()
			collider.shape = box
			collider.transform = arm.translated_local(Vector3(RootsPlan.TILE / 4.0, HIGH / 2.0, 0))
			add_child(collider)


## Half a tile of bars toward each neighbour that they join, with X leading there.
func _arms(tile: Vector2i) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for edge: RootsPlan.Edge in RootsPlan.Edge.values():
		var beside := _plan.at(tile + RootsPlan.step(edge))
		if beside == "" or beside in NEIGHBOURS:
			result.append(Transform3D(Basis(Vector3.UP, PI / 2.0 - PI / 2.0 * edge), _plan.spot(tile)))
	return result


func _forge(m: Masonry) -> void:
	const HALF := RootsPlan.TILE / 2.0
	for tile in _plan.tiles_of(RoomPlan.LATTICE):
		var arms := _arms(tile)
		var spot := _plan.spot(tile)
		m.trim(Vector3(0.24, HIGH + 0.3, 0.24), Portcullis.IRON.darkened(0.15), spot + Vector3.UP * (HIGH + 0.3) / 2.0)
		m.shape(PartMesh.new().cone(0.0, 0.17, 0.4, Portcullis.IRON.lightened(0.1), Vector3.ZERO), Transform3D(Basis.IDENTITY, spot + Vector3.UP * (HIGH + 0.5)))
		for arm in arms:
			m.within(arm, func() -> void:
				for up in RAILS:
					m.trim(Vector3(HALF, BAR, BAR * 1.3), Portcullis.IRON.lightened(0.1), Vector3(HALF / 2.0, up, 0))
				for along: float in [APART, APART * 2.0]:
					m.trim(Vector3(BAR, HIGH, BAR), Portcullis.IRON, Vector3(along, HIGH / 2.0, 0)))
