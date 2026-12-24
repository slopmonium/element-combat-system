extends TestCase
## The wheel that shows the team and its reactions.

const E := Emblem.Id


func test_the_names_of_reactions_cover_nobody() -> void:
	var table := BattleRules.from_data().reactions
	_check_names(table, WheelMeasures.roomy(), RoomyTeamLayout.SIDE_WIDTH, [])
	# In the upper corners of the compact wheel lie "Undo" and "Resume", however low the screen is.
	var corner := Vector2(CompactTeamLayout.SIDE_WIDTH, CompactTeamLayout.NEEDED.y + CompactTeamLayout.WHEEL_DROP * 2.0) / -2.0
	var undo := Rect2(corner + CompactTeamLayout.UNDO.position, CompactTeamLayout.UNDO.size)
	var resume := Rect2(corner + Vector2(CompactTeamLayout.SIDE_WIDTH, 0) + MenuTop.TOUCH_BUTTON.position, MenuTop.TOUCH_BUTTON.size)
	_check_names(table, WheelMeasures.compact(), CompactTeamLayout.SIDE_WIDTH, [undo, resume])


func _check_names(table: ReactionTable, measures: WheelMeasures, width: float, buttons: Array[Rect2]) -> void:
	var panel := Rect2(-width / 2.0, -measures.wanted.y / 2.0, width, measures.wanted.y)
	for emblem in Emblem.ALL:
		check(panel.encloses(measures.portrait_rect(emblem)), "%d fits" % emblem)
		for button in buttons:
			check(not button.intersects(measures.portrait_rect(emblem)), "%d leaves the buttons free" % emblem)
	for a: int in Emblem.COUNT:
		for b in range(a + 1, Emblem.COUNT):
			for c in range(b + 1, Emblem.COUNT):
				var labels: Array[Rect2] = []
				for pair: Array in [[a, b], [a, c], [b, c]]:
					labels.append(measures.label_rect(pair[0], pair[1], table.find(pair[0], pair[1]).display_name))
				for index in labels.size():
					check(not labels[index].intersects(labels[(index + 1) % 3]), "%d %d %d: the names stay apart" % [a, b, c])
					for emblem in Emblem.ALL:
						check(not labels[index].intersects(measures.portrait_rect(emblem)), "%d %d %d: name %d leaves %d free" % [a, b, c, index, emblem])
					for button in buttons:
						check(not labels[index].intersects(button), "%d %d %d: name %d leaves the buttons free" % [a, b, c, index])
					check(panel.encloses(labels[index]), "%d %d %d: name %d fits" % [a, b, c, index])


func test_new_reactions_are_told_apart() -> void:
	var plan := TeamPlan.new()
	var all := Roster.all()
	plan.begin([all[E.CROWN], all[E.FANG], all[E.VEIL]] as Array[CharacterDefinition])
	plan.try_out(all[E.TORCH])
	var pairs := TeamPair.all_of(plan, BattleRules.from_data().reactions)
	check_equal(pairs.map(func(pair: TeamPair) -> bool: return pair.is_new), [true, true, false], "only those with the one tried out")
	check_equal(pairs[0].first, E.TORCH, "who stands in the chosen place")


func test_every_character_has_a_portrait() -> void:
	for character in Roster.all():
		check(character.portrait != null, "%s" % character.id)


func test_the_lens_puts_feet_where_the_page_wants_them() -> void:
	const FOV := 25.0
	const ASPECT := 16.0 / 9.0
	var feet: PackedVector2Array = [Vector2(0.12, 0.76), Vector2(0.33, 0.76), Vector2(0.54, 0.76)]
	var lens := LineupFraming.lens_position(feet, 2.0, ASPECT, FOV)
	for index in feet.size():
		var seen := Vector3(index - 1.0, 0, 0) - lens
		var half_height := -seen.z * tan(deg_to_rad(FOV) / 2.0)
		check_near(0.5 + seen.x / half_height / ASPECT / 2.0, feet[index].x, "across, %d" % index)
		check_near(0.5 - seen.y / half_height / 2.0, feet[index].y, "down, %d" % index)
