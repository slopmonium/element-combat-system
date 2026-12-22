extends TestCase

const E := Emblem.Id


func _book() -> LawBook:
	var law := LawDefinition.new()
	law.emblem = E.TORCH
	law.modifiers = { Stat.Id.ATTACK_SPEED: 0.3 }
	return LawBook.new([law])


func test_strength_depends_on_distance_from_the_ruler() -> void:
	var book := _book()
	check_near(book.modifiers_for(E.TORCH, E.TORCH)[Stat.Id.ATTACK_SPEED], 0.3, "follower")
	check_near(book.modifiers_for(E.FANG, E.TORCH)[Stat.Id.ATTACK_SPEED], 0.15, "neighbour")
	check(book.modifiers_for(E.VEIL, E.TORCH).is_empty(), "two apart gets nothing")
	check_near(book.modifiers_for(E.CROWN, E.TORCH)[Stat.Id.DAMAGE], -0.2, "opposite is weakened")


func test_no_ruler_no_law() -> void:
	check(_book().modifiers_for(E.TORCH, E.NONE).is_empty(), "nothing applies")


func test_stat_block_sums_and_replaces_sources() -> void:
	var stats := StatBlock.new()
	stats.set_source(&"law", { Stat.Id.DAMAGE: 0.5 })
	stats.set_source(&"status", { Stat.Id.DAMAGE: -0.2 })
	check_near(stats.value(Stat.Id.DAMAGE), 1.3, "sum")
	stats.set_source(&"law", {})
	check_near(stats.value(Stat.Id.DAMAGE), 0.8, "law replaced")
	check_near(stats.value(Stat.Id.ECHO_DAMAGE), 0.0, "extras start at zero")
