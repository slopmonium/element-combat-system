class_name FruitStands
extends LightStands
## Where the glowing fruit of the Threshold grows: on a bough from the wall, on a vine from the ceiling,
## and in a nest on the floor.

const BOUGH_HIGH := 3.5
const VINE_HIGH := 5.6

static var _shapes: Dictionary[StringName, ArrayMesh] = {}


func torch() -> Node3D:
	return _bearing(_grown(&"bough", func(m: Masonry, chance: RandomNumberGenerator) -> void:
		RootWork.root(m, [Vector3(0.1, 2.3, -0.1), Vector3(0.05, 3.1, 0.1), Vector3(0, BOUGH_HIGH + 0.2, 0.25), Vector3(0, BOUGH_HIGH, 0.45)] as Array[Vector3], 0.13, 0.05, chance)
		RootWork.root(m, [Vector3(0.02, 3.2, 0.15), Vector3(-0.35, 3.7, 0.25), Vector3(-0.6, 3.6, 0.4)] as Array[Vector3], 0.06, 0.02, chance)),
		FruitLook.new(4, 0.36, 11.0, LampStrength.of(13.0)), Vector3(0, BOUGH_HIGH, 0.44))


func bowl() -> Node3D:
	var lying := FruitLook.new(1, 0.95, 15.0, LampStrength.of(14.0))
	return _bearing(_grown(&"nest", func(m: Masonry, chance: RandomNumberGenerator) -> void:
		RootWork.nest(m, 0.8, 0.75, 44, chance)), lying, Vector3.UP * 1.9)


func lantern(high: float) -> Node3D:
	return _bearing(_grown(&"vine_%.1f" % high, func(m: Masonry, chance: RandomNumberGenerator) -> void:
		RootWork.root(m, [Vector3(0.3, high, 0.1), Vector3(-0.12, (high + VINE_HIGH) / 2.0, 0), Vector3(0, VINE_HIGH, 0)] as Array[Vector3], 0.12, 0.05, chance)),
		FruitLook.new(6, 0.5, 16.0, LampStrength.of(13.0)), Vector3.UP * VINE_HIGH)


## Nobody bakes there.
func oven() -> Node3D:
	return bowl()


static func _grown(title: StringName, grow: Callable) -> Node3D:
	if title not in _shapes:
		var m := Masonry.new()
		var chance := RandomNumberGenerator.new()
		chance.seed = hash(title)
		grow.call(m, chance)
		_shapes[title] = m.part.mesh()
	return RoomDevice.seen(_shapes[title], WorldMaterial.living_wood())


static func _bearing(stand: Node3D, fruit: FruitLook, at: Vector3) -> Node3D:
	fruit.position = at
	stand.add_child(fruit)
	return stand
