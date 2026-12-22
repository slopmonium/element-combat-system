extends TestCase
## Grass goes along with the camera and only a map says where it may stand, so a house that
## was moved without the map would have a meadow in its parlour.

const LOW := 0.09
const HIGH := 0.45


func test_no_grass_grows_through_a_floor() -> void:
	var tarry := (load("res://scenes/tarry.tscn") as PackedScene).instantiate() as Node3D
	tree.root.add_child(tarry)
	for frame in 3:
		await tree.physics_frame
	var space := tarry.get_world_3d().direct_space_state
	var map := TarryGrowth.map()
	var covered: PackedStringArray = []
	for x in range(-46, 45, 2):
		for z in range(-10, 58, 2):
			var at := Vector2(x + 0.4, z + 0.4)
			if map.is_bare(at):
				continue
			var ground := Vector3(at.x, TarryLand.height(at), at.y)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(ground + Vector3.UP * HIGH, ground + Vector3.UP * LOW, Structure.LAYERS))
			if not hit.is_empty() and hit.normal.y > 0.9 and hit.collider is not TarryLand:
				covered.append("%s %s" % [at, tarry.get_path_to(hit.collider)])
	check_equal(covered, PackedStringArray(), "floors with grass in them")
	tarry.free()
