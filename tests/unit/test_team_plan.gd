extends TestCase
## Putting a team together.

var _all := Roster.all()


func _plan() -> TeamPlan:
	var plan := TeamPlan.new()
	plan.begin([_all[0], _all[1], _all[2]] as Array[CharacterDefinition])
	return plan


func test_whoever_is_picked_takes_the_chosen_place() -> void:
	var plan := _plan()
	plan.choose_place(1)
	plan.pick(_all[4])
	check_equal(plan.members, [_all[0], _all[4], _all[2]], "the second was replaced")
	check(plan.is_different(), "another team")


func test_picking_a_member_shows_their_place() -> void:
	var plan := _plan()
	plan.pick(_all[2])
	check_equal(plan.place, 2, "their place")
	check(not plan.is_different(), "the same team")
	check(not plan.can_undo(), "nothing to undo")


func test_trying_someone_out_changes_nothing() -> void:
	var plan := _plan()
	plan.try_out(_all[5])
	check_equal(plan.shown(), [_all[5], _all[1], _all[2]], "shown in the first place")
	plan.choose_place(2)
	check_equal(plan.shown(), [_all[0], _all[1], _all[5]], "and moved to the third")
	plan.try_out(_all[1])
	check_equal(plan.tried, null, "a member is not tried out")
	check(not plan.is_different(), "the same team")


func test_places_and_moves_go_round() -> void:
	var plan := _plan()
	plan.choose_place(-1)
	check_equal(plan.place, 2, "before the first comes the last")
	plan.move(1)
	check_equal(plan.members, [_all[2], _all[1], _all[0]], "traded places")
	check_equal(plan.place, 0, "the choice moved along")
	check(plan.is_different(), "another order is another team")


func test_undo_goes_back_step_by_step() -> void:
	var plan := _plan()
	plan.pick(_all[3])
	plan.move(1)
	plan.undo()
	check_equal(plan.members, [_all[3], _all[1], _all[2]], "the move")
	check_equal(plan.place, 0, "and the choice")
	plan.undo()
	check(not plan.can_undo() and not plan.is_different(), "back at the start")
	plan.undo()
	check_equal(plan.members.size(), 3, "nothing more to undo")
