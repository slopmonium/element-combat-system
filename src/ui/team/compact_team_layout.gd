class_name CompactTeamLayout
extends TeamLayout
## The team page for a small screen that is held in both hands. The wheel takes the whole
## height, under the right thumb. One strip explains whatever was touched last. Nobody is tried
## out, because a finger cannot point without pressing: a tap swaps, and what it changed about
## the reactions lights up.

const NEEDED := Vector2(980, 510)
const SIDE_WIDTH := 520.0
const MARGIN := 14.0
const GAP := 8.0
## The height of the menu's tabs. The figures and their plates keep below, or they take its taps.
const HEADROOM := 70.0
## Metres that have to fit between the feet and the tabs.
const TALLEST := 1.85
## The wheel stands a little low, to keep clear of the buttons in the upper corners.
const WHEEL_DROP := 5.0
const UNDO := Rect2(14, 9, 100, 62)

var _members: Array[MemberPlate] = []
var _strip := TeamStrip.new()
## Whose reactions light up, because they just joined.
var _joined: CharacterDefinition
## Whose reaction is being explained.
var _asked: Array[Emblem.Id] = []


## [param whole] is the menu's area, tabs included.
func _init(plan: TeamPlan, whole: Control) -> void:
	super(plan, NEEDED, WheelMeasures.compact(), whole)


func _ready() -> void:
	for index in Team.SIZE:
		var plate := MemberPlate.new(index)
		plate.pressed.connect(_act.bind(_plan.choose_place.bind(index)))
		plate.taken_by.connect(func(from: int) -> void: _act(_bring.bind(from, index)))
		_members.append(plate)
		add_child(plate)
	_strip.moved.connect(func(step: int) -> void: _act(_plan.move.bind(step)))
	add_child(_strip)
	_wheel.picked.connect(_pick)
	_wheel.asked.connect(_explain)
	add_child(_wheel)
	_undo.pressed.connect(_act.bind(_plan.undo))
	_undo.add_theme_font_size_override(&"font_size", TeamStrip.TEXT + 2)
	add_child(_undo)
	super()


func show_plan(pairs: Array[TeamPair]) -> void:
	var shown := _plan.shown()
	for index in _members.size():
		_members[index].show_member(shown[index], index == _plan.place)
	_strip.show_member(shown[_plan.place])
	for pair in pairs:
		pair.is_told = pair.has(_joined.emblem) if _joined else false
		if _asked and pair.has(_asked[0]) and pair.has(_asked[1]):
			pair.is_told = true
			_strip.show_pair(pair)
	_wheel.show_plan(_plan, pairs)
	_undo.visible = _plan.can_undo()


func ground_width() -> float:
	return SIDE_WIDTH


## Whatever is done, what was pointed out before is over.
func _act(deed: Callable) -> void:
	_joined = null
	_asked = []
	deed.call()


func _pick(character: CharacterDefinition) -> void:
	var is_joining := not character in _plan.members
	_joined = character if is_joining else null
	_asked = []
	_plan.pick(character)


## Pressing the same name again puts the explanation away.
func _explain(pair: TeamPair) -> void:
	var is_over := _asked == [pair.first, pair.second]
	_joined = null
	_asked = []
	if not is_over:
		_asked = [pair.first, pair.second]
	outdated.emit()


func _arrange() -> void:
	var left := size.x - SIDE_WIDTH
	_strip.position = Vector2(MARGIN, size.y - MARGIN - TeamStrip.HEIGHT)
	_strip.size = Vector2(left - MARGIN * 2.0, TeamStrip.HEIGHT)
	_wheel.position = Vector2(left, WHEEL_DROP)
	_wheel.size = Vector2(SIDE_WIDTH, size.y)
	_undo.position = Vector2(left, 0) + UNDO.position
	_undo.size = UNDO.size
	var low := _strip.position.y - GAP
	var standing := low - MemberPlate.HEIGHT - _footing() - HEADROOM
	_line_up(minf((left - MARGIN * 2.0) / _members.size(), standing / TALLEST * Lineup.SPACING), GAP, HEADROOM, low)
	arranged.emit()


func _plates() -> Array[MemberPlate]:
	return _members


func _footing() -> float:
	return 12.0
