class_name PackLook
extends Node3D
## The appearance of a pack: a wolf made of shadow for each of its animals. They come out of the
## back of whoever called them.

const SMALLEST := 0.88
const TALLEST := 1.08
## Where the pelt is, seen from the chest.
const PELT := Vector3(0, 0.10, 0.22)

var _pack: HuntingPack
var _wolves: Array[ShadowWolf] = []


func _init(pack: HuntingPack) -> void:
	_pack = pack


func _process(delta: float) -> void:
	while _wolves.size() < _pack.hunters.size():
		_wolves.append(ShadowWolf.new(randf_range(SMALLEST, TALLEST), randf()))
		add_child(_wolves[-1])
	var step := Engine.get_physics_interpolation_fraction()
	for index in _wolves.size():
		_draw(_wolves[index], _pack.hunters[index].body, step, delta)


func _draw(wolf: ShadowWolf, animal: PackAnimal, step: float, delta: float) -> void:
	var at := animal.was_at.lerp(animal.place, step)
	wolf.form(animal.presence)
	if animal.leap:
		if animal.presence < 1.0 and not animal.is_fading:
			at = _pelt().lerp(at, animal.presence)
		wolf.fly(at, animal.leap.direction(), animal.leap.share(), delta)
	else:
		wolf.run(at, animal.heading, animal.speed, delta)


## Where they come from. The caller may be off the field by the time one of them comes back.
func _pelt() -> Vector3:
	var visual := ActorVisual.of(_pack.caller.body) if is_instance_valid(_pack.caller) and _pack.caller.on_field else null
	return visual.joint(&"torso") * PELT if visual else _pack.leader_at + Vector3.UP
