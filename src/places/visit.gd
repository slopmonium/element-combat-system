class_name Visit
## What is remembered for as long as the team goes from place to place on foot. Travelling by the
## menu begins a new visit.

## The place that the team has just come out of, or empty.
static var came_from: StringName

static var _memories: Dictionary[StringName, Dictionary] = {}


## What a place remembers. It may write into it whatever outlasts the scene.
static func memory_of(place: StringName) -> Dictionary:
	return _memories.get_or_add(place, {})


static func begin() -> void:
	came_from = &""
	_memories.clear()


## The team walks out of [param place], and into another.
static func leave(place: StringName) -> void:
	came_from = place
