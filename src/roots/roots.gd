class_name Roots
extends Place
## The Roots: a hall under the court of the Commons, with three wings in which opposite beliefs have
## been fighting each other for ages, and a chamber below that opens once all three are finished.

const ID := &"roots"
const ABOVE := &"commons"
## Where a defeated team wakes up, and whoever climbs out of the chamber.
const HEAD_OF_HALL := Vector3(0, 0.1, 10.5)
const FINISHED := &"finished_wings"

@export var atmosphere: Atmosphere
@export var sounds: RootsSounds
@export var vfx: RootsVfx
@export var chamber: DeepChamber

var wings: Array[RootsWing] = []
var lid: DeepLid

var _mood: RootsMood
var _battle: Battle
var _team: Team
var _is_leaving := false


func _ready() -> void:
	var definitions := WingDefinition.all()
	lid = DeepLid.new(definitions)
	add_child(lid)
	for definition in definitions:
		var wing := RootsWing.new(definition)
		wings.append(wing)
		wing.called_up.connect(called_up.emit)
		wing.sent_home.connect(sent_home.emit)
		wing.finished.connect(_on_finished.bind(definition.id))
		for room in wing.all_rooms():
			room.furnished.connect(_listen_to)
			if room.exit():
				_attend(room.exit())
		add_child(wing)
	_mood = RootsMood.new(atmosphere, wings)
	add_child(_mood)
	chamber.left.connect(_climb_out)
	for id: StringName in _finished():
		for wing in wings:
			if wing.definition.id == id:
				wing.stand_open()
				lid.show_finished(id, true)


func host(battle: Battle) -> void:
	_battle = battle
	_host_wings()


func welcome(team: Team) -> void:
	_team = team
	_mood.follow(team)
	_host_wings()


func _host_wings() -> void:
	if _battle and _team:
		for wing in wings:
			wing.host(_battle, _team)


## The wing in which they fell begins anew. What was finished stays so.
func fall_back() -> Vector3:
	for wing in wings:
		if not wing.is_finished and wing.contains(_team.active.global_position):
			wing.begin()
	return HEAD_OF_HALL


func show_quality(quality: GraphicsQuality, advanced: bool) -> void:
	atmosphere.show_quality(quality, advanced)
	WorldMaterial.show_detail(quality.surface_detail, quality.reflections != GraphicsQuality.Reflections.OFF)


func streams() -> Array[AudioStream]:
	return sounds.all_streams()


func _physics_process(_delta: float) -> void:
	if _team == null or _team.active == null or _is_leaving:
		return
	var at := _team.active.global_position
	if at.z > RootsHall.top_of_stairs().z and at.y > RootsHall.top_of_stairs().y - 1.0:
		_is_leaving = true
		bound_for.emit(ABOVE)


## What is finished is remembered for as long as the visit lasts.
func _finished() -> Array:
	return Visit.memory_of(ID).get_or_add(FINISHED, [])


func _on_finished(id: StringName) -> void:
	_finished().append(id)
	lid.show_finished(id)


func _climb_out() -> void:
	_team.active.motor.stop()
	_team.active.global_position = HEAD_OF_HALL
	_team.active.reset_physics_interpolation()


func _listen_to(fittings: RoomFittings) -> void:
	for device in fittings.devices:
		_attend(device)
	if fittings.refuge:
		sounds.listen_to_refuge(fittings.refuge)


func _attend(device: RoomDevice) -> void:
	sounds.listen_to(device)
	vfx.listen_to(device)
