class_name LampHook
extends Usable
## A hook where the last lamp can hang.

enum Stand { WALL, POST, NONE }

@export var stand := Stand.POST
## There is always someone looking here.
@export var is_watched_over := false
## This one is over the lamplighter's own door.
@export var is_own_door := false


func _ready() -> void:
	available = false
	reach = 2.7
	if stand != Stand.NONE:
		add_child(Structure.seen("tarry_hook_%d" % stand, _build, TarryMaterial.built()))


## Where the lamp's ring goes, in the world.
func lamp_place() -> Vector3:
	return global_position


func _build(m: Masonry) -> void:
	m.trim(Vector3(0.05, 0.05, 0.62), TarryPaint.IRON, Vector3(0, 0.06, 0.26))
	m.trim(Vector3(0.05, 0.12, 0.05), TarryPaint.IRON, Vector3(0, 0.0, 0))
	m.trim(Vector3(0.04, 0.04, 0.44), TarryPaint.IRON, Vector3(0, -0.12, 0.38), Vector3(-40, 0, 0))
	if stand == Stand.POST:
		m.trim(Vector3(0.13, 2.5, 0.13), TarryPaint.TIMBER, Vector3(0, -0.95, 0.56))
