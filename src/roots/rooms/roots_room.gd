class_name RootsRoom
extends Node3D
## A room of the Roots. Its way out opens once everything in it is done.

signal solved
signal called_up(who: Inhabitant)
signal sent_home(who: Inhabitant)
signal furnished(fittings: RoomFittings)

## How near the team has to be, in metres to the walls, for anything to happen in here, for its
## people to stay, and for it to be seen.
const AWAKE := 6.0
const KEEPS := 13.0
const SEEN := 30.0

var definition: RoomDefinition
## Whether one can get here from where the team is without going through another room. A room on the
## other side of a wall stays dark and asleep, however near it is.
var is_within_reach := true
var is_solved := false
var foes: RoomFoes
var fittings: RoomFittings

var _wing: WingDefinition
var _title: String
var _doors: Array[RoomDoor]
var _exit: Portcullis
var _to_do := 0
var _half: Vector2
var _battle: Battle
var _team: Team
## The fires in here, or one pale light in rooms that nobody has furnished yet.
var _lights: RoomLights
var _light: OmniLight3D
var _warmth: RoomWarmth
var _way_stone: WayStone


## The second of [param doors] is the way out, which opens. A room with only one has none.
func _init(title: String, room: RoomDefinition, wing: WingDefinition, doors: Array[RoomDoor]) -> void:
	name = title.to_pascal_case()
	_title = title
	definition = room
	_wing = wing
	_doors = doors
	_half = room.plan().half()
	if doors.size() > 1:
		_exit = Portcullis.new(wing.door.x, wing.light, wing.door.y + 0.4, wing.bars)
		_exit.transform = doors[1].place().translated_local(Vector3(0, 0, -RootsPlan.WALL / 2.0))


func _ready() -> void:
	add_child(RoomShell.new("roots_" + _title, definition, _wing, _doors))
	var plan := definition.plan()
	if RoomLights.are_in(plan):
		_lights = RoomLights.new(plan, _wing, _doors)
		_warmth = RoomWarmth.new(_lights)
		add_child(_lights)
	else:
		_add_pale_light()
	if _exit:
		add_child(_exit)
	if _exit and _lights:
		_way_stone = WayStone.new(_wing.light)
		_way_stone.transform = _doors[1].place().translated_local(Vector3(0, _wing.door.y + 1.7, 0.6))
		add_child(_way_stone)
	begin()


func host(battle: Battle, team: Team) -> void:
	_battle = battle
	_team = team
	if _exit:
		_exit.host(battle, team)
	fittings.host(battle, team)


## Everything is as if nobody had ever been here.
func begin() -> void:
	if foes:
		foes.send_home()
	if fittings:
		remove_child(fittings)
		fittings.queue_free()
	is_solved = false
	_to_do = definition.tasks
	foes = RoomFoes.new(definition, _wing, global_transform)
	foes.called_up.connect(called_up.emit)
	foes.sent_home.connect(sent_home.emit)
	foes.cleared.connect(_finish.bind(RoomDefinition.Task.FOES))
	fittings = RoomFittings.new(definition, _wing)
	fittings.process_mode = Node.PROCESS_MODE_DISABLED
	fittings.lamps_lit.connect(_finish.bind(RoomDefinition.Task.LAMPS))
	fittings.stones_solved.connect(_finish.bind(RoomDefinition.Task.STONES))
	fittings.mistaken.connect(foes.let_loose)
	add_child(fittings)
	furnished.emit(fittings)
	if _battle:
		fittings.host(_battle, _team)
	if _warmth:
		_warmth.begin(fittings.lamps, _to_do == 0)
	_open_exit(_to_do == 0, true)
	if _to_do == 0:
		is_solved = true


## As someone leaves it who has been here before.
func stand_open() -> void:
	foes.left.clear()
	_to_do = 0
	is_solved = true
	_open_exit(true, true)
	if _warmth:
		_warmth.finish()


func contains(at: Vector3) -> bool:
	return _away(at) <= 0.0


func _physics_process(_delta: float) -> void:
	if _team == null or _team.active == null:
		return
	var away := _away(_team.active.global_position)
	visible = away < SEEN
	if not is_within_reach:
		away = INF
	if _lights:
		_lights.show_from(away)
	else:
		_light.visible = away < KEEPS
	var is_awake := away < AWAKE
	fittings.process_mode = Node.PROCESS_MODE_INHERIT if is_awake or (away < KEEPS and fittings.can_process()) else Node.PROCESS_MODE_DISABLED
	if is_awake:
		foes.call_up()
		if _warmth:
			_warmth.pass_by(to_local(_team.active.global_position))
	elif away > KEEPS:
		foes.send_home()


## Metres to the nearest wall, below 0 for whoever is inside. On another storey nobody is near.
func _away(at: Vector3) -> float:
	var here := to_local(at)
	if absf(here.y) > PitWatch.DEPTH * -2.5:
		return INF
	var out := Vector2(absf(here.x) - _half.x, absf(here.z) - _half.y)
	return maxf(out.x, out.y) if maxf(out.x, out.y) < 0.0 else out.maxf(0.0).length()


func _open_exit(open: bool, at_once := false) -> void:
	if _exit:
		_exit.move(open, at_once)
	if _way_stone:
		_way_stone.show_open(open, at_once)


func _add_pale_light() -> void:
	_light = OmniLight3D.new()
	_light.position.y = 5.0
	_light.light_color = _wing.light
	_light.light_energy = 1.1
	_light.omni_range = _half.x * 1.7
	_light.omni_attenuation = 0.7
	add_child(_light)


func _finish(task: RoomDefinition.Task) -> void:
	if is_solved:
		return
	_to_do &= ~task
	if _to_do != 0:
		return
	is_solved = true
	_open_exit(true)
	if _warmth:
		_warmth.finish()
	if _exit:
		_exit.tell(RoomDevice.Deed.DONE)
	solved.emit()


## The gate of the way out, for whoever listens to it. Null if there is none.
func exit() -> Portcullis:
	return _exit
