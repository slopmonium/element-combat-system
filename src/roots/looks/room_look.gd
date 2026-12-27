@abstract
class_name RoomLook
extends RefCounted
## Builds what is seen of a room, and its floor. Each wing chooses one. What is solid about walls
## and pillars is up to [RoomShell].

const FLOOR_THICK := 1.0
## Pits have to look deep.
const PIT_DEEP := 9.0

var room: RoomDefinition
var plan: RoomPlan
var wing: WingDefinition
var doors: Array[RoomDoor]


func _init(of_room: RoomDefinition, in_wing: WingDefinition, with_doors: Array[RoomDoor]) -> void:
	room = of_room
	plan = of_room.plan()
	wing = in_wing
	doors = with_doors


static func of(for_room: RoomDefinition, in_wing: WingDefinition, with_doors: Array[RoomDoor]) -> RoomLook:
	match in_wing.look:
		WingDefinition.Look.GAOL:
			return GaolLook.new(for_room, in_wing, with_doors)
	return PlainLook.new(for_room, in_wing, with_doors)


@abstract func raise(m: Masonry) -> void


@abstract func pillar_high() -> float


## How thick the floor is, which is seen at the edge of a pit.
func floor_thick() -> float:
	return PIT_DEEP if plan.has(RoomPlan.PIT + RoomPlan.CRUMBLING) else FLOOR_THICK


## Calls [param work] with every row of floor that is not broken by a pit: its first tile, how many
## there are, and its middle.
func for_each_strip(work: Callable) -> void:
	for y in plan.size.y:
		var from := 0
		for x in plan.size.x + 1:
			if x == plan.size.x or plan.at(Vector2i(x, y)) in [RoomPlan.PIT, RoomPlan.CRUMBLING]:
				if x > from:
					work.call(Vector2i(from, y), x - from, plan.middle_of(Rect2i(from, y, x - from, 1)))
				from = x + 1
