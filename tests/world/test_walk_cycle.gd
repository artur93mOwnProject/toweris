extends TestCase
## Testy wyboru klatki animacji chodu w trakcie kroku.


func test_first_step_plays_first_half() -> void:
	var cycle := WalkCycle.new(6)
	assert_eq(cycle.frame_at(0.0), 0)
	assert_eq(cycle.frame_at(0.4), 1)
	assert_eq(cycle.frame_at(0.9), 2)
	assert_eq(cycle.frame_at(1.0), 2, "koniec kroku zostaje w swojej połowie")


func test_next_step_plays_second_half_then_wraps() -> void:
	var cycle := WalkCycle.new(6)
	cycle.next_step()
	assert_eq(cycle.frame_at(0.0), 3)
	assert_eq(cycle.frame_at(0.9), 5)
	cycle.next_step()
	assert_eq(cycle.frame_at(0.0), 0, "trzeci krok wraca do pierwszej połowy")


func test_reset_starts_from_first_frame() -> void:
	var cycle := WalkCycle.new(6)
	cycle.next_step()
	cycle.reset()
	assert_eq(cycle.frame_at(0.0), 0)


func test_odd_and_tiny_frame_counts_stay_in_range() -> void:
	var cycle := WalkCycle.new(1)
	assert_eq(cycle.frame_at(0.5), 0)
	cycle.next_step()
	assert_eq(cycle.frame_at(0.5), 0)
	var odd := WalkCycle.new(5)
	odd.next_step()
	assert_true(odd.frame_at(1.0) < 5)
