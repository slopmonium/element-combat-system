class_name Structure
## Fills a body with something of Tarry built by [Masonry], and with what grows on it there.

const LAYERS := Stonework.LAYERS
const TRIFLES_REACH := Stonework.TRIFLES_REACH


## [param raise] is given a [Masonry] to build with. [param title] names it for [ReadyMade].
static func fill(body: PhysicsBody3D, title: String, raise: Callable, material: Material) -> void:
	var built := Stonework.once(raise)
	Stonework.fill(body, title, built, material)
	_show_growth(body, title, built)


## A structure that stays where it is.
static func fixed(title: String, raise: Callable, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	fill(body, title, raise, material)
	return body


## Something built the same way that nobody bumps into.
static func seen(title: String, raise: Callable, material: Material) -> Node3D:
	var node := Node3D.new()
	var built := Stonework.once(raise)
	Stonework.show(node, title, built, material)
	_show_growth(node, title, built)
	return node


static func shine() -> StandardMaterial3D:
	return Stonework.shine()


static func _show_growth(node: Node3D, title: String, built: Callable) -> void:
	_show_plants(node, ReadyMade.take(title + "_leaves", func() -> MultiMesh: return built.call().leaves.gather()), TarryMaterial.leaves())
	_show_plants(node, ReadyMade.take(title + "_tufts", func() -> MultiMesh: return built.call().tufts.gather()), TarryMaterial.sod())


static func _show_plants(body: Node3D, plants: MultiMesh, material: Material) -> void:
	if plants.instance_count == 0:
		return
	var seen := Canopy.show(plants, material)
	if material == TarryMaterial.sod():
		seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(seen)
