extends TestCase
## Schody domu bohatera: parter i piętro to ten sam bieg (/wnetrza), trasy zaczynają się i kończą tam, gdzie trzeba.


func test_flight_and_opening_are_in_the_same_place() -> void:
	var flight := HouseStairs.GROUND_FLIGHT.merge(HouseStairs.GROUND_ENTRY)
	var well := Rect2i(HouseStairs.UPPER_WELL.position, Vector2i(HouseStairs.UPPER_WELL.size.x, 1))
	assert_eq(flight, well, "bieg na parterze leży pod otworem na piętrze")
	assert_eq(HouseStairs.UPPER_ENTRY.position, flight.end - Vector2i.ONE, "górny stopień na piętrze = górny koniec biegu")


func test_going_up_ends_on_top_and_arrival_starts_at_bottom() -> void:
	var top: Vector2i = StairWalk.cells(HouseStairs.GROUND_ENTRY.position, HouseStairs.UP).back()
	assert_eq(top, HouseStairs.UPPER_ENTRY.position, "wejście po biegu kończy się na górnym stopniu")
	assert_eq(StairWalk.start_for(HouseStairs.UPPER_LANDING, HouseStairs.ARRIVE_UPPER), HouseStairs.GROUND_ENTRY.position,
		"na piętrze bohater wyłania się z dołu tego samego biegu")


func test_going_down_ends_at_bottom_and_arrival_starts_on_top() -> void:
	var bottom: Vector2i = StairWalk.cells(HouseStairs.UPPER_ENTRY.position, HouseStairs.DOWN).back()
	assert_eq(bottom, HouseStairs.GROUND_ENTRY.position)
	assert_eq(StairWalk.start_for(HouseStairs.GROUND_FOOT, HouseStairs.ARRIVE_GROUND), HouseStairs.UPPER_ENTRY.position)


func test_hero_climbs_on_ground_floor_and_sinks_upstairs() -> void:
	var up := HouseStairs.ground_lifts(HouseStairs.GROUND_ENTRY.position, HouseStairs.UP)
	assert_eq(up.front(), 0)
	assert_true(up.back() > 0, "na parterze w górę")
	var down := HouseStairs.upper_lifts(HouseStairs.UPPER_ENTRY.position, HouseStairs.DOWN)
	assert_true(down.back() < 0, "na piętrze w głąb otworu")
	var arrive := HouseStairs.ground_lifts(HouseStairs.UPPER_ENTRY.position, HouseStairs.ARRIVE_GROUND)
	assert_eq(arrive.back(), 0, "po zejściu bohater stoi na podłodze")
