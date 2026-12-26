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
var is_solved := false
var foes: RoomFoes
var fittings: RoomFittings

var _wing: WingDefinition
var _title: String
var _doors: Array[RootsPlan.Edge]
var _exit: Portcullis
var _to_do := 0
var _half: float
var _battle: Battle
var _team: Team
var _light := OmniLight3D.new()


## [param way_out] is the side that opens, or -1 if none has to.
func _init(title: String, room: RoomDefinition, wing: WingDefinition, doors: Array[RootsPlan.Edge], way_out := -1) -> void:
	name = title.to_pascal_case()
	_title = title
	definition = room
	_wing = wing
	_doors = doors
	_half = room.plan().half()
	if way_out >= 0:
		_exit = Portcullis.new(RootsPlan.DOOR_WIDE, wing.light)
		_exit.position = RootsPlan.outward(way_out as RootsPlan.Edge) * (_half + RootsPlan.WALL / 2.0)
		_exit.rotation.y = -PI / 2.0 * way_out


func _ready() -> void:
	add_child(RoomShell.new("roots_" + _title, definition.plan(), _wing, _doors))
	_light.position.y = 5.0
	_light.light_color = _wing.light
	_light.light_energy = 1.1
	_light.omni_range = _half * 1.7
	_light.omni_attenuation = 0.7
	add_child(_light)
	if _exit:
		add_child(_exit)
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
	if _exit:
		_exit.move(_to_do == 0, true)
	if _to_do == 0:
		is_solved = true


## As someone leaves it who has been here before.
func stand_open() -> void:
	foes.left.clear()
	_to_do = 0
	is_solved = true
	if _exit:
		_exit.move(true, true)


func contains(at: Vector3) -> bool:
	return _away(at) <= 0.0


func _physics_process(_delta: float) -> void:
	if _team == null or _team.active == null:
		return
	var away := _away(_team.active.global_position)
	visible = away < SEEN
	_light.visible = away < KEEPS
	var is_awake := away < AWAKE
	fittings.process_mode = Node.PROCESS_MODE_INHERIT if is_awake or (away < KEEPS and fittings.can_process()) else Node.PROCESS_MODE_DISABLED
	if is_awake:
		foes.call_up()
	elif away > KEEPS:
		foes.send_home()


## Metres to the nearest wall, below 0 for whoever is inside. On another storey nobody is near.
func _away(at: Vector3) -> float:
	var here := to_local(at)
	if absf(here.y) > PitWatch.DEPTH * -2.5:
		return INF
	var out := Vector2(absf(here.x) - _half, absf(here.z) - _half)
	return maxf(out.x, out.y) if maxf(out.x, out.y) < 0.0 else out.maxf(0.0).length()


func _finish(task: RoomDefinition.Task) -> void:
	if is_solved:
		return
	_to_do &= ~task
	if _to_do != 0:
		return
	is_solved = true
	if _exit:
		_exit.move(true)
		_exit.tell(RoomDevice.Deed.DONE)
	solved.emit()


## The gate of the way out, for whoever listens to it. Null if there is none.
func exit() -> Portcullis:
	return _exit
