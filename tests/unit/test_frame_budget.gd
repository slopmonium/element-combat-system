extends TestCase


func test_smooth_frames_stay_within_budget() -> void:
	check(not _any_exceeded(16.7, FrameBudget.WINDOW * 3), "60 frames a second is fine")


func test_a_window_of_slow_frames_exceeds_it() -> void:
	check(not _any_exceeded(30.0, FrameBudget.WINDOW - 1), "too early to tell")
	check(_any_exceeded(30.0, FrameBudget.WINDOW), "a full window of slow frames")


func test_a_single_pause_does_not_count() -> void:
	var budget := FrameBudget.new()
	for frame in FrameBudget.WINDOW * 2:
		check(not budget.is_exceeded_by(5000.0 if frame == 40 else 16.7), "frame %d" % frame)


func test_a_chosen_frame_limit_is_not_a_sign_of_trouble() -> void:
	var budget := FrameBudget.new(30)
	for frame in FrameBudget.WINDOW * 2:
		check(not budget.is_exceeded_by(33.4), "frame %d" % frame)


func _any_exceeded(frame_ms: float, count: int) -> bool:
	var budget := FrameBudget.new()
	for frame in count:
		if budget.is_exceeded_by(frame_ms):
			return true
	return false
