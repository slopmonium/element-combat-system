class_name RoomLights
extends Node3D
## The fires that light a room and the passages that belong to it, where its drawing has them. They
## come up as one gets nearer, so that a room does not suddenly turn bright behind its gate.

## Metres to the walls at which they are fully seen, and not at all.
const FULL := 6.0
const NONE := 19.0

var _lamps: Array[RoomLamp] = []
## Those in the passages, which nobody has to wake.
var _awake: Array[RoomLamp] = []


func _init(room: RoomDefinition, wing: WingDefinition, doors: Array[RoomDoor]) -> void:
	var plan := room.plan()
	var stands := LightStands.of(wing)
	var outline := RoomOutline.new(plan, doors, wing.door.x)
	for tile in plan.tiles_of(RoomPlan.TORCH):
		_lamps.append(_put(stands.torch(), outline.post_near(tile).translated_local(Vector3(0, 0, 0.42))))
	for spot in plan.spots_of(RoomPlan.BRAZIER):
		_lamps.append(_put(stands.bowl(), Transform3D(Basis.IDENTITY, spot)))
	for spot in plan.spots_of(RoomPlan.LANTERN):
		_lamps.append(_put(stands.lantern(wing.high), Transform3D(Basis.IDENTITY, spot)))
	for tile in plan.tiles_of(RoomPlan.OVEN):
		_lamps.append(_put(stands.oven(), GaolGoods.facing(plan, tile)))
	var depth := RoomLook.of(room, wing, doors).wall_depth()
	for tile in plan.tiles_of(RoomPlan.SCRIPT):
		_lamps.append(_put(stands.writing(), plan.wall_beside(tile).translated_local(Vector3(0, 0, depth))))
	for door in doors:
		if door.passage > 0.0:
			var beside := Vector3(-wing.door.x / 2.0 + 0.32, 0, -RootsPlan.WALL - door.passage / 2.0)
			_awake.append(_put(stands.torch(), door.place() * Transform3D(Basis(Vector3.UP, PI / 2.0), beside)))
	cool(true)


## [param away] is how many metres it is to the walls.
func show_from(away: float) -> void:
	var share := 1.0 - smoothstep(FULL, NONE, away)
	for lamp in _lamps + _awake:
		lamp.share = share


## Nobody has been here for long.
func cool(at_once := false) -> void:
	for lamp in _lamps:
		lamp.warm(false, at_once)
	for lamp in _awake:
		lamp.warm(true, at_once)


## Wakes those for which [param asked] says yes. It is given their place in the room.
func warm(asked: Callable) -> void:
	for lamp in _lamps:
		if asked.call(lamp.get_parent().position):
			lamp.warm(true)


func _put(stand: Node3D, place: Transform3D) -> RoomLamp:
	stand.transform = place
	add_child(stand)
	return stand.get_child(0)
