extends TestCase

const E := Emblem.Id


func test_first_mark_sticks_without_reacting() -> void:
	var slot := MarkSlot.new()
	check_equal(slot.apply(E.CROWN), E.NONE, "no reaction")
	check_equal(slot.emblem, E.CROWN, "marked")


func test_same_emblem_only_refreshes() -> void:
	var slot := MarkSlot.new()
	slot.apply(E.CROWN)
	slot.advance(5.0)
	check_equal(slot.apply(E.CROWN), E.NONE, "no reaction")
	check_near(slot.time_left, MarkSlot.DURATION, "refreshed")


func test_collision_consumes_both_marks() -> void:
	var slot := MarkSlot.new()
	slot.apply(E.CROWN)
	check_equal(slot.apply(E.TORCH), E.CROWN, "returns the earlier emblem")
	check_equal(slot.emblem, E.NONE, "nothing left")


func test_lockout_after_a_reaction() -> void:
	var slot := MarkSlot.new()
	slot.apply(E.CROWN)
	slot.apply(E.TORCH)
	slot.apply(E.FANG)
	check_equal(slot.emblem, E.NONE, "locked out")
	slot.advance(MarkSlot.LOCKOUT)
	slot.apply(E.FANG)
	check_equal(slot.emblem, E.FANG, "open again")


func test_mark_expires() -> void:
	var slot := MarkSlot.new()
	slot.apply(E.VEIL)
	slot.advance(MarkSlot.DURATION + 0.1)
	check_equal(slot.emblem, E.NONE, "expired")
