extends TestCase
## Where a hit sends whoever it strikes.


func test_a_blow_throws_away_from_the_attacker() -> void:
	var hit := HitDefinition.new()
	hit.knockback = 6.0
	hit.lift = 2.0
	check(hit.push_on(Vector3(0, 0.4, -3)).is_equal_approx(Vector3(0, 2, -6)), "away and up, however far they stand")


func test_a_whirlwind_drags_toward_its_middle() -> void:
	var hit := HitDefinition.new()
	hit.gathers = 0.5
	var near := hit.push_on(Vector3(0, 0, -2))
	var far := hit.push_on(Vector3(0, 0, -6))
	check(near.z > 0.0 and is_zero_approx(near.y), "back to the middle, along the ground")
	check_near(far.z / near.z, 3.0, "whoever is further away comes faster, so that all arrive together")


## The ground stops whoever is pushed at a known rate, so the speed says how far they get.
func test_it_drags_the_share_of_the_way_it_says() -> void:
	check_near(HitDefinition.SPEED_FOR_A_METRE, ActorMotor.PUSH_FRICTION, "as strong as the ground's hold")
