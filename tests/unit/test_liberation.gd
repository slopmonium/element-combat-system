extends TestCase
## What the Commons know about who holds the lands.

const E := Emblem.Id


func _camp(land: Emblem.Id) -> Camp:
	var definition := CampDefinition.new()
	definition.at = Vector2(0, 100)
	var member := CampMember.new()
	member.definition = load("res://data/enemies/grunt.tres")
	definition.members.append(member)
	return Camp.new(land, definition)


func test_a_land_is_free_after_its_last_camp() -> void:
	var liberation := Liberation.new()
	var camps: Array[Camp] = [_camp(E.TORCH), _camp(E.TORCH), _camp(E.FANG)]
	for camp in camps:
		liberation.count_in(camp)
	var told := []
	liberation.camp_cleared.connect(func(land: Emblem.Id, left: int) -> void: told.append([land, left]))
	liberation.freed.connect(func(land: Emblem.Id) -> void: told.append(land))
	check_equal(liberation.state_of(E.TORCH), Liberation.State.HELD, "held at first")
	check_equal(liberation.state_of(E.VEIL), Liberation.State.EMPTY, "nobody ever camped there")
	check(not liberation.is_free(E.VEIL), "which is not the same as freed")
	camps[0].left[0].fell.emit()
	check(not liberation.is_free(E.TORCH), "one is left")
	camps[1].left[0].fell.emit()
	check_equal(told, [[E.TORCH, 1], [E.TORCH, 0], E.TORCH], "told in order")
	check_equal(liberation.free_lands(), [E.TORCH] as Array[Emblem.Id], "free lands")
