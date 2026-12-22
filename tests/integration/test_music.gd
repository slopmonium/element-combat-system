extends TestCase
## Music in the assembled game. Fades and playback keep to real time, so these wait for real.

const E := Emblem.Id

var _sandbox: Sandbox
var _deck: MusicDeck


func after_each() -> void:
	if _sandbox:
		_sandbox.free()
	if _deck:
		_deck.free()
	tree.paused = false


func _stage() -> SoundStage:
	return _sandbox.get_node(^"Sound")


func _begin() -> void:
	_sandbox = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	tree.root.add_child(_sandbox)
	_sandbox.spawner.clear()
	await tree.physics_frame


func _really_wait(seconds: float) -> void:
	var until := Time.get_ticks_msec() + seconds * 1000.0
	while Time.get_ticks_msec() < until:
		await tree.process_frame


func _until(condition: Callable, seconds := 6.0) -> bool:
	var limit := Time.get_ticks_msec() + seconds * 1000.0
	while Time.get_ticks_msec() < limit:
		if condition.call():
			return true
		await tree.process_frame
	return false


func _quick_deck(remembered: float) -> MusicDeck:
	var track: MusicTrack = (load("res://data/music/fight.tres") as MusicTrack).duplicate()
	track.fade_in = 0.05
	track.fade_out = 0.05
	track.remembered = remembered
	_deck = MusicDeck.new()
	_deck.track = track
	tree.root.add_child(_deck)
	return _deck


func test_a_track_goes_on_where_it_stopped() -> void:
	var deck := _quick_deck(5.0)
	deck.rise()
	await _really_wait(0.6)
	deck.sink()
	check(await _until(func() -> bool: return not deck.player.playing), "it falls silent")
	await _really_wait(0.3)
	deck.rise()
	await tree.process_frame
	check(deck.player.get_playback_position() > 0.4, "it goes on, at %.2f s" % deck.player.get_playback_position())


func test_a_track_starts_over_after_a_long_break() -> void:
	var deck := _quick_deck(0.2)
	deck.rise()
	await _really_wait(0.6)
	deck.sink()
	await _really_wait(0.5)
	deck.rise()
	await tree.process_frame
	check(deck.player.get_playback_position() < 0.3, "from the beginning, at %.2f s" % deck.player.get_playback_position())


func test_a_track_that_is_called_back_while_fading_does_not_jump() -> void:
	var deck := _quick_deck(5.0)
	deck.track.fade_out = 2.0
	deck.rise()
	await _really_wait(0.5)
	deck.sink()
	await _really_wait(0.3)
	deck.rise()
	await tree.process_frame
	check(deck.player.get_playback_position() > 0.7, "it never stopped, at %.2f s" % deck.player.get_playback_position())


func test_the_music_follows_the_fight() -> void:
	await _begin()
	var stage := _stage()
	var peace := stage.decks[0]
	var fight := stage.decks[1]
	check(await _until(func() -> bool: return peace.player.playing), "peace at first")
	check(not fight.player.playing, "no fight yet")
	var enemy := _sandbox.spawner.spawn(load("res://data/enemies/grunt.tres"), E.TORCH, Vector3.ZERO)
	enemy.get_node(^"Brain").set_physics_process(false)
	enemy.global_position = _sandbox.team.active.global_position + Vector3(0, 0, -3)
	check(await _until(func() -> bool: return fight.player.playing), "an enemy nearby starts the battle music")
	check(await _until(func() -> bool: return not peace.player.playing), "the calm music falls silent")
	_sandbox.spawner.clear()
	check(await _until(func() -> bool: return peace.player.playing, 10.0), "peace returns")
	check(not stage.watch.is_fighting, "the fight is over")


func test_a_takeover_hushes_the_score() -> void:
	await _begin()
	var bus := AudioServer.get_bus_index(ScoreLevel.BUS)
	_sandbox.battle.compass.push(E.FANG, 500.0, Faction.Id.PLAYER)
	check(await _until(func() -> bool: return AudioServer.get_bus_volume_db(bus) < -8.0), "the score steps back")
	check(await _until(func() -> bool: return is_zero_approx(AudioServer.get_bus_volume_db(bus))), "and returns")


func test_the_menu_hushes_the_score_and_keeps_it_playing() -> void:
	await _begin()
	var bus := AudioServer.get_bus_index(ScoreLevel.BUS)
	check(await _until(func() -> bool: return _stage().decks[0].player.playing), "the calm music plays")
	_sandbox.hud.menu.open()
	check(await _until(func() -> bool: return AudioServer.get_bus_volume_db(bus) < -6.0), "quieter")
	var before := _stage().decks[0].player.get_playback_position()
	await _really_wait(0.3)
	check(_stage().decks[0].player.get_playback_position() > before, "still playing")
	_sandbox.hud.menu.close()
	check(await _until(func() -> bool: return is_zero_approx(AudioServer.get_bus_volume_db(bus))), "back to normal")


func test_the_sliders_move_the_buses() -> void:
	await _begin()
	var volume: VolumeSettings = _sandbox.get_node(^"Volume")
	volume.store = VolumeStore.new("user://test_sound.cfg")
	var bus := AudioServer.get_bus_index(&"Effects")
	volume.set_level(VolumeSettings.Channel.EFFECTS, 0.5)
	check_near(AudioServer.get_bus_volume_db(bus), linear_to_db(0.25), "a quarter of the amplitude", 0.01)
	volume.set_level(VolumeSettings.Channel.EFFECTS, 1.0)
	check_near(AudioServer.get_bus_volume_db(bus), 0.0, "full", 0.01)
	DirAccess.remove_absolute("user://test_sound.cfg")


func test_walking_is_heard_and_standing_is_not() -> void:
	await _begin()
	var steps: Array[int] = [0]
	_sandbox.team.active.stepped.connect(func() -> void: steps[0] += 1)
	for frame in 40:
		await tree.physics_frame
	check_equal(steps[0], 0, "steps while standing")
	Input.action_press(&"move_forward")
	for frame in 60:
		await tree.physics_frame
	Input.action_release(&"move_forward")
	check(steps[0] >= 3 and steps[0] <= 9, "%d steps in a second of running" % steps[0])
