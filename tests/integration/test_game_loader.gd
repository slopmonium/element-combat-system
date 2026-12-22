extends TestCase
## The way into the game, through the loading screen.

const PATIENCE := 600


func test_the_game_opens_behind_the_loading_screen() -> void:
	var loader: GameLoader = (load("res://scenes/loading.tscn") as PackedScene).instantiate()
	var screen := loader.screen
	tree.root.add_child(loader)
	var game: Sandbox = null
	var shares: PackedFloat32Array = []
	for frame in PATIENCE:
		if not is_instance_valid(loader):
			break
		shares.append(screen.bar.share)
		for child in tree.root.get_children():
			if child is Sandbox:
				game = child
				if game.process_mode == Node.PROCESS_MODE_DISABLED:
					check(game.team.active.velocity.is_zero_approx(), "nothing moves while loading")
		await tree.process_frame
	check(not is_instance_valid(loader), "the loading screen leaves")
	check(game != null, "the game is there")
	if game:
		check(game.can_process(), "and runs")
		check_equal(tree.current_scene, game, "as the current scene")
		game.free()
	for index in range(1, shares.size()):
		check(shares[index] >= shares[index - 1], "the bar never goes back")
