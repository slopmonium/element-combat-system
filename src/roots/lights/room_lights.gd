class_name RoomLights
extends Node3D
## The fires that light a room and the passages that belong to it, where its drawing has them. They
## come up as one gets nearer, so that a room does not suddenly turn bright behind its gate.

const LETTERS := RoomPlan.TORCH + RoomPlan.BRAZIER + RoomPlan.LANTERN + RoomPlan.OVEN
const FIRE := Color("ff9440")
const EMBERS := Color("ff6e2c")
## Metres to the walls at which they are fully seen, and not at all.
const FULL := 6.0
const NONE := 26.0

var _flames: Array[FlameLook] = []


func _init(plan: RoomPlan, wing: WingDefinition, doors: Array[RoomDoor]) -> void:
	var outline := RoomOutline.new(plan, doors, wing.door.x)
	for tile in plan.tiles_of(RoomPlan.TORCH):
		_put(FireStands.torch(FIRE), outline.post_near(tile).translated_local(Vector3(0, 0, 0.42)))
	for spot in plan.spots_of(RoomPlan.BRAZIER):
		_put(FireStands.bowl(FIRE), Transform3D(Basis.IDENTITY, spot))
	for spot in plan.spots_of(RoomPlan.LANTERN):
		_put(FireStands.lantern(FIRE, wing.high), Transform3D(Basis.IDENTITY, spot))
	for tile in plan.tiles_of(RoomPlan.OVEN):
		_put(FireStands.oven(EMBERS), GaolGoods.facing(plan, tile))
	for door in doors:
		if door.passage > 0.0:
			var beside := Vector3(-wing.door.x / 2.0 + 0.32, 0, -RootsPlan.WALL - door.passage / 2.0)
			_put(FireStands.torch(FIRE), door.place() * Transform3D(Basis(Vector3.UP, PI / 2.0), beside))


## Whether a room has any light of its own.
static func are_in(plan: RoomPlan) -> bool:
	return plan.has(LETTERS)


## [param away] is how many metres it is to the walls.
func show_from(away: float) -> void:
	var share := 1.0 - smoothstep(FULL, NONE, away)
	for flame in _flames:
		flame.share = share


func _put(stand: Node3D, place: Transform3D) -> void:
	stand.transform = place
	add_child(stand)
	_flames.append(stand.get_child(0))
