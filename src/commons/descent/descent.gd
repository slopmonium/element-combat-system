class_name Descent
extends Node3D
## The way down under the court. It stays shut until every land is free, and then the floor sinks
## into steps, with a ray of light above them for whoever is far away.

signal opened
## Somebody walked down into the dark.
signal entered

const RAY := Color("ffe9b8")
const RAY_HIGH := 90.0

@export var court_floor: CourtFloor

var team: Team
var is_open := false

var _steps: SinkingSteps
var _well := Stairwell.new()
var _ray := MeshInstance3D.new()


func _ready() -> void:
	_steps = SinkingSteps.new(court_floor.paving)
	add_child(_steps)
	_well.hide()
	add_child(_well)
	_ray.mesh = PartMesh.new().box(Vector3(0.22, RAY_HIGH, 0.22), RAY, Vector3(0, RAY_HIGH / 2.0 - CourtOpening.DEPTH, -CourtOpening.LONG / 2.0 + 1.0)).mesh()
	_ray.material_override = Stonework.shine()
	_ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ray.hide()
	add_child(_ray)
	set_physics_process(false)


## Shows whenever a land is freed, and opens after the last.
func follow(liberation: Liberation) -> void:
	liberation.freed.connect(func(land: Emblem.Id) -> void:
		court_floor.show_free(land)
		if Emblem.ALL.all(liberation.is_free):
			open())


## [param at_once] for whoever comes back through it.
func open(at_once := false) -> void:
	if is_open:
		return
	is_open = true
	_well.show()
	_ray.show()
	_steps.open(at_once)
	set_physics_process(true)
	opened.emit()


## Where whoever comes up stands, and which way that is, in degrees.
static func way_out() -> Vector3:
	return Vector3(0, 0.1, CourtOpening.LONG / 2.0 + 1.6)


func _physics_process(_delta: float) -> void:
	if team == null or team.active == null:
		return
	var at := to_local(team.active.global_position)
	if absf(at.x) < CourtOpening.WIDE / 2.0 and at.y < -CourtOpening.DEPTH / 2.0 and at.z < -CourtOpening.LONG / 2.0 - CourtOpening.THRESHOLD:
		set_physics_process(false)
		entered.emit()
