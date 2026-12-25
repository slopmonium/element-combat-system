@abstract
class_name TeamLayout
extends ScaledRoom
## One way to arrange the pieces of the team page. The figures stand in the world on the left,
## and the wheel has a ground of its own on the right.

## Something lies elsewhere now.
signal arranged
## It wants to be shown the plan again.
signal outdated

var _plan: TeamPlan
var _wheel: TeamWheel
var _undo := Button.new()


func _init(plan: TeamPlan, needed: Vector2, measures: WheelMeasures, filled: Control) -> void:
	super(needed, filled)
	_plan = plan
	_wheel = TeamWheel.new(Roster.all(), measures)


func _ready() -> void:
	_undo.text = "Undo"
	_undo.focus_mode = Control.FOCUS_NONE # a key does it as well
	resized.connect(_arrange)
	_arrange()


## Shows the plan as it is now. [param pairs] are the reactions of the team that is shown.
@abstract func show_plan(pairs: Array[TeamPair]) -> void


func name_keys(_device: DeviceMonitor.Device) -> void:
	pass


## How much of the width the ground on the right takes.
@abstract func ground_width() -> float


@abstract func _arrange() -> void


@abstract func _plates() -> Array[MemberPlate]


## How far the feet stand above the plates.
@abstract func _footing() -> float


func focus_on(character: CharacterDefinition, quietly: bool) -> void:
	_wheel.focus_on(character, quietly)


## Where the feet of the members belong on the screen, as shares of its size.
func feet() -> PackedVector2Array:
	var result: PackedVector2Array = []
	for plate in _plates():
		var at := Vector2(plate.size.x / 2.0, plate.size.y - plate.card_height() - _footing())
		result.append(plate.get_global_transform() * at / get_viewport_rect().size)
	return result


## Stands the plates next to each other, in the middle of what is left of the ground. They reach
## from [param high] down to [param low], and everything in between can be pressed.
func _line_up(pitch: float, gap: float, high: float, low: float) -> void:
	var plates := _plates()
	var first := (size.x - ground_width() - pitch * plates.size()) / 2.0
	for index in plates.size():
		plates[index].position = Vector2(first + pitch * index + gap / 2.0, high)
		plates[index].size = Vector2(pitch - gap, low - high)


func _bring(from: int, to: int) -> void:
	_plan.choose_place(from)
	_plan.move(to - from)
