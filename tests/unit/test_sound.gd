extends TestCase
## Where music goes on, which cues may sound, the volumes, and that no sound is missing.

const PATH := "user://test_sound.cfg"
const C := VolumeSettings.Channel


func after_each() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)


func _cue(variations: int) -> SoundCue:
	var cue := SoundCue.new()
	for index in variations:
		var stream := AudioStreamGenerator.new()
		cue.variations.append(stream)
	return cue


func test_music_goes_on_where_it_stopped_if_the_break_was_short() -> void:
	var memory := MusicMemory.new()
	check_equal(memory.place(500.0, 90.0), 0.0, "the first time, from the beginning")
	memory.leave(42.5, 500.0)
	check_equal(memory.place(560.0, 90.0), 42.5, "a minute later, the same place")
	check_equal(memory.place(590.0, 90.0), 42.5, "just in time")
	check_equal(memory.place(591.0, 90.0), 0.0, "too late, from the beginning")


func test_a_cue_waits_for_its_gap() -> void:
	var turns := CueTurns.new()
	var cue := _cue(2)
	cue.gap = 0.1
	check(turns.take(cue, 1.0) != null, "sounds")
	check(turns.take(cue, 1.05) == null, "too soon")
	check(turns.take(_cue(1), 1.05) != null, "another cue is free to sound")
	check(turns.take(cue, 1.11) != null, "sounds again")


func test_only_so_many_of_a_cue_sound_at_once() -> void:
	var turns := CueTurns.new()
	var cue: SoundCue = (load("res://data/sounds/combat/crown.tres") as SoundCue).duplicate()
	cue.gap = 0.0
	cue.voices = 2
	var length := cue.variations[0].get_length()
	check(turns.take(cue, 0.0) != null, "first")
	check(turns.take(cue, 0.1) != null, "second")
	check(turns.take(cue, 0.2) == null, "no third")
	check(turns.take(cue, length + 0.05) != null, "the first has ended")


func test_no_variation_sounds_twice_in_a_row() -> void:
	var turns := CueTurns.new()
	var cue := _cue(3)
	var last: AudioStream = null
	for turn in 40:
		var stream := turns.take(cue, turn)
		check(stream != last, "turn %d repeats" % turn)
		last = stream


func test_volumes_survive_a_restart() -> void:
	var levels: Dictionary[VolumeSettings.Channel, float] = {C.OVERALL: 1.0, C.MUSIC: 0.35, C.EFFECTS: 0.0}
	VolumeStore.new(PATH).save(levels)
	var again: Dictionary[VolumeSettings.Channel, float] = {C.OVERALL: 0.5, C.MUSIC: 0.5, C.EFFECTS: 0.5}
	VolumeStore.new(PATH).recall(again)
	check_equal(again, levels, "same levels")


func test_nonsense_in_the_volume_file_is_ignored() -> void:
	var file := ConfigFile.new()
	file.set_value(VolumeStore.SECTION, "overall", 40.0)
	file.set_value(VolumeStore.SECTION, "music", "loud")
	file.set_value(VolumeStore.SECTION, "effects", 0.25)
	file.save(PATH)
	var levels: Dictionary[VolumeSettings.Channel, float] = {C.OVERALL: 0.5, C.MUSIC: 0.5, C.EFFECTS: 0.5}
	VolumeStore.new(PATH).recall(levels)
	check_equal(levels, {C.OVERALL: 0.5, C.MUSIC: 0.5, C.EFFECTS: 0.25} as Dictionary[VolumeSettings.Channel, float], "only the real level")


func test_silence_is_silent_and_full_is_untouched() -> void:
	check_near(SoundMixer.decibels(1.0), 0.0, "full")
	check(SoundMixer.decibels(0.0) <= -79.0, "nothing")


func test_every_bus_exists() -> void:
	for bus: StringName in SoundMixer.BUSES.values() + [ScoreLevel.BUS]:
		check(AudioServer.get_bus_index(bus) >= 0, "%s is missing" % bus)


func test_every_weapon_emblem_and_reaction_has_a_sound() -> void:
	var sounds: CombatSoundSet = load("res://data/sounds/combat/combat_sounds.tres")
	for weapon: FigureDefinition.Weapon in FigureDefinition.Weapon.values():
		for heavy: bool in [false, true]:
			check(_sounds(sounds.swing_of(weapon, heavy)), "swing of weapon %d" % weapon)
			check(_sounds(sounds.blow_of(weapon, heavy)), "blow of weapon %d" % weapon)
	for emblem in Emblem.ALL:
		check(_sounds(sounds.emblems.get(emblem)), "emblem %d" % emblem)
	for distance in range(1, Emblem.OPPOSITE_DISTANCE + 1):
		check(_sounds(sounds.reactions.get(distance)), "family %d" % distance)
	for name: StringName in [&"shot", &"parry", &"stagger", &"defeat", &"ultimate", &"rally", &"glint", &"danger"]:
		check(_sounds(sounds.get(name)), name)


func test_every_voice_belongs_to_a_creature_and_goes_with_what_it_does() -> void:
	for voice in CreatureVoice.all():
		var owners := EnemySpawner.archetypes().filter(func(enemy: EnemyDefinition) -> bool: return enemy.id == voice.creature)
		check_equal(owners.size(), 1, "%s exists" % voice.creature)
		var enemy: EnemyDefinition = owners[0]
		var abilities := enemy.abilities() + _in_peace(enemy)
		for score in voice.calls:
			var ability := abilities.filter(func(each: AbilityDefinition) -> bool: return each.id == score.ability)
			check_equal(ability.size(), 1, "%s does %s" % [voice.creature, score.ability])
			for moment in score.moments:
				check(moment.time < ability[0].duration and _sounds(moment.cue), "%s sounds in time" % score.ability)


## What it does in its sleep, wherever it has a place to sleep.
## What those of its kind do on the Commons while nobody comes.
func _in_peace(enemy: EnemyDefinition) -> Array:
	var result: Array = []
	for land in LandDefinition.all():
		for camp in land.camps:
			for member in camp.members:
				if member.definition != enemy:
					continue
				var known := [member.pastime] + ([member.sleep.stir, member.sleep.rise, member.sleep.lie_down] if member.sleep else [])
				for ability: AbilityDefinition in known:
					if ability and not ability in result:
						result.append(ability)
	return result


func test_every_sound_is_unpacked_while_loading() -> void:
	var prepared: Array = []
	for destination in Journey.all():
		prepared.append_array(_prepared_for(destination))
	for folder: String in ["res://assets/audio/music", "res://assets/audio/effects"]:
		for file in ResourceLoader.list_directory(folder):
			check(folder.path_join(file) in prepared, "%s is not" % file)


func test_no_place_unpacks_the_music_of_another() -> void:
	for destination in Journey.all():
		var prepared := _prepared_for(destination)
		check(PlaceVoice.of(destination.id).calm.stream.resource_path in prepared, "%s has its own" % destination.id)
		for other in Journey.all():
			var is_shared := PlaceVoice.of(other.id).calm == PlaceVoice.of(destination.id).calm
			check(is_shared or PlaceVoice.of(other.id).calm.stream.resource_path not in prepared, "%s has that of %s too" % [destination.id, other.id])


## The paths of the sounds that are prepared on the way to a place.
func _prepared_for(destination: PlaceDefinition) -> Array:
	var stage: SoundStage = (load("res://scenes/sound_stage.tscn") as PackedScene).instantiate()
	stage.voice = PlaceVoice.of(destination.id)
	var place: Place = (load(destination.scene) as PackedScene).instantiate()
	var streams := stage.all_streams() + place.streams()
	stage.free()
	place.free()
	return streams.map(func(stream: AudioStream) -> String: return stream.resource_path)


func test_every_credit_says_whose_work_it_is() -> void:
	var credits := ResourceFolder.load_all(CreditsPage.FOLDER)
	check(credits.size() > 20, "there are credits")
	var readme := FileAccess.get_file_as_string("res://README.md")
	for credit: Credit in credits:
		for detail in [credit.title, credit.author, credit.link, credit.licence, credit.licence_link]:
			check(not detail.is_empty(), "%s lacks something" % credit.resource_path)
		check(credit.link in readme, "the README does not name %s" % credit.title)


func _sounds(cue: SoundCue) -> bool:
	return cue != null and not cue.variations.is_empty() and not cue.variations.has(null)
