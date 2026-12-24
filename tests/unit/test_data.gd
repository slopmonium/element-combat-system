extends TestCase
## The data files are complete and agree with the design.


func test_every_pair_has_a_working_reaction() -> void:
	var rules := BattleRules.from_data()
	check_equal(rules.reactions.all().size(), 15, "number of reactions")
	for a in Emblem.ALL:
		for b in Emblem.ALL:
			if a < b:
				var reaction := rules.reactions.find(a, b) as CombatReaction
				check(reaction != null, "reaction for %d and %d" % [a, b])
				check(reaction != null and not reaction.effects.is_empty(), "effects for %d and %d" % [a, b])


func test_every_accord_also_damages() -> void:
	for reaction: CombatReaction in BattleRules.from_data().reactions.all():
		if reaction.family() == ReactionDefinition.Family.ACCORD:
			var has_pulse := reaction.effects.any(func(effect: ReactionEffect) -> bool: return effect is BlastEffect)
			check(has_pulse, "%s has a damaging pulse" % reaction.display_name)


## Players must never lose all control to a Tension reaction.
func test_tension_never_stuns_or_tames_the_player() -> void:
	const FORBIDDEN := StatusDefinition.Affliction.STUNNED | StatusDefinition.Affliction.TAMED
	for reaction: CombatReaction in BattleRules.from_data().reactions.all():
		for effect in reaction.effects:
			var afflict := effect as AfflictEffect
			if afflict == null or reaction.family() != ReactionDefinition.Family.TENSION:
				continue
			check(afflict.player_status != null, "%s has a player version" % reaction.display_name)
			if afflict.player_status:
				check(afflict.player_status.afflictions & FORBIDDEN == 0, "%s keeps the player in control" % reaction.display_name)


func test_every_emblem_has_a_law_and_a_presentation() -> void:
	var rules := BattleRules.from_data()
	for emblem in Emblem.ALL:
		check(rules.laws.law_of(emblem) != null, "law of %d" % emblem)
		check(EmblemCatalog.info(emblem) != null, "presentation of %d" % emblem)


func test_one_complete_character_per_emblem() -> void:
	var emblems := Roster.all().map(func(character: CharacterDefinition) -> int: return character.emblem)
	check_equal(emblems, [0, 1, 2, 3, 4, 5], "emblems in the roster")
	for character in Roster.all():
		check(character.combo.size() >= 3, "%s has a combo" % character.id)
		for ability: AbilityDefinition in [character.charged, character.skill, character.ultimate, character.dodge, character.parry]:
			check(ability != null, "%s has a full kit" % character.id)


func test_ability_ids_do_not_clash() -> void:
	for character in Roster.all():
		var ids := {}
		for ability: AbilityDefinition in character.combo + [character.charged, character.skill, character.ultimate, character.dodge, character.parry]:
			check(not ids.has(ability.id), "%s uses %s once" % [character.id, ability.id])
			ids[ability.id] = true


func test_every_character_can_mark() -> void:
	for character in Roster.all():
		check(_marks(character.skill), "%s marks with its skill" % character.id)


func test_every_animation_exists_in_the_built_in_figure() -> void:
	for character in Roster.all():
		if character.visual:
			continue
		for ability: AbilityDefinition in character.combo + [character.charged, character.skill, character.ultimate, character.dodge, character.parry]:
			check(PoseLibrary.has(ability.animation), "animation %s" % ability.animation)
	for enemy in EnemySpawner.archetypes():
		if enemy.visual:
			continue
		for attack in enemy.attacks:
			check(PoseLibrary.has(attack.ability.animation), "animation %s" % attack.ability.animation)


func _marks(ability: AbilityDefinition) -> bool:
	return ability.cues.any(func(cue: AbilityCue) -> bool:
		if cue is StrikeCue:
			return (cue as StrikeCue).hit.marks
		if cue is FieldCue:
			return (cue as FieldCue).field.hit.marks
		return cue is ShootCue and (cue as ShootCue).projectile.hit.marks)


## Exporting writes layout resets onto the children of an editable instance, so a scene that
## works in the editor falls apart in the build. Give the inner scene's root exports instead.
func test_no_scene_edits_the_inside_of_another() -> void:
	for file in ResourceLoader.list_directory("res://scenes"):
		var text := FileAccess.get_file_as_string("res://scenes/" + file)
		check(not text.contains("[editable path="), "%s leaves its instances closed" % file)


func test_the_saved_theme_matches_the_design_tokens() -> void:
	var saved: Theme = load(ArcaneTheme.PATH)
	var built := ArcaneTheme.build()
	for type in built.get_color_type_list():
		for color in built.get_color_list(type):
			check_equal(saved.get_color(color, type).to_html(), built.get_color(color, type).to_html(), "%s %s" % [type, color])
	for type in built.get_stylebox_type_list():
		for box in built.get_stylebox_list(type):
			var made := built.get_stylebox(box, type) as StyleBoxFlat
			var kept := saved.get_stylebox(box, type) as StyleBoxFlat
			if made and kept:
				check_equal(kept.bg_color.to_html(), made.bg_color.to_html(), "%s %s" % [type, box])
