class_name ScoreLevel
extends Node
## Makes the score step back while something else should be heard. The strongest wish counts.

const BUS := &"Score"
const DECIBELS_PER_SECOND := 28.0

var _wishes: Dictionary[StringName, float] = {}
var _time := Stopwatch.new(INF)

@onready var _bus := AudioServer.get_bus_index(BUS)


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	AudioServer.set_bus_volume_db(_bus, 0.0)


## [param decibels] is how much quieter.
func hush(who: StringName, decibels: float) -> void:
	_wishes[who] = decibels


func release(who: StringName) -> void:
	_wishes.erase(who)


func _process(_delta: float) -> void:
	var wanted := 0.0
	for wish: float in _wishes.values():
		wanted = minf(wanted, -wish)
	var level := AudioServer.get_bus_volume_db(_bus)
	var step := DECIBELS_PER_SECOND * _time.lap()
	if not is_equal_approx(level, wanted):
		AudioServer.set_bus_volume_db(_bus, move_toward(level, wanted, step))
