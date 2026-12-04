extends TestCase
## Testy czasu intro.

var timeline: IntroTimeline
var started: Array[int] = []
var finished_count := 0


func before_each() -> void:
	timeline = IntroTimeline.new()
	timeline.slide_started.connect(func(i: int) -> void: started.append(i))
	timeline.finished.connect(func() -> void: finished_count += 1)


func after_each() -> void:
	timeline = null  # sygnały trzymają ten test: zrywamy cykl referencji


func test_start_shows_first_slide() -> void:
	timeline.start([4.0, 4.0] as Array[float])
	assert_eq(timeline.index, 0)
	assert_eq(started, [0] as Array[int])


func test_slides_advance_with_time() -> void:
	timeline.start([4.0, 4.0, 4.0] as Array[float])
	timeline.update(5.0)
	assert_eq(timeline.index, 1)
	assert_almost(timeline.elapsed, 1.0)


func test_long_frame_can_skip_several_slides() -> void:
	timeline.start([1.0, 1.0, 1.0, 1.0] as Array[float])
	timeline.update(2.5)
	assert_eq(timeline.index, 2)
	assert_eq(started, [0, 1, 2] as Array[int])


func test_finishes_after_last_slide_once() -> void:
	timeline.start([2.0, 2.0] as Array[float])
	timeline.update(10.0)
	timeline.update(1.0)
	assert_true(timeline.is_finished())
	assert_eq(finished_count, 1)


func test_brightness_fades_in_and_out() -> void:
	timeline.start([6.0] as Array[float])
	assert_almost(timeline.brightness(), 0.0, 0.0001, "start z czerni")
	timeline.update(0.5)
	assert_almost(timeline.brightness(), 0.5)
	timeline.update(2.5)
	assert_almost(timeline.brightness(), 1.0, 0.0001, "środek kadru")
	timeline.update(2.5)
	assert_almost(timeline.brightness(), 0.5, 0.0001, "zejście do czerni")


func test_short_slide_fades_over_half_its_time() -> void:
	timeline.start([1.0] as Array[float])
	timeline.update(0.5)
	assert_almost(timeline.brightness(), 1.0)


func test_progress_goes_from_zero_to_one() -> void:
	timeline.start([4.0, 4.0] as Array[float])
	timeline.update(1.0)
	assert_almost(timeline.progress(), 0.25)


func test_next_slide_jumps_immediately() -> void:
	timeline.start([10.0, 10.0] as Array[float])
	timeline.update(3.0)
	timeline.next_slide()
	assert_eq(timeline.index, 1)
	assert_almost(timeline.elapsed, 0.0)


func test_next_slide_on_last_finishes() -> void:
	timeline.start([10.0] as Array[float])
	timeline.next_slide()
	assert_true(timeline.is_finished())


func test_skip_finishes_once() -> void:
	timeline.start([10.0, 10.0] as Array[float])
	timeline.skip()
	timeline.skip()
	assert_true(timeline.is_finished())
	assert_eq(finished_count, 1)


func test_empty_intro_finishes_immediately() -> void:
	timeline.start([] as Array[float])
	assert_true(timeline.is_finished())
