extends TestCase
## Trasy mieszkańców: dochodzą do przystanków, omijają ściany i ustępują, gdy ktoś stoi na drodze.

const A := Vector2i(0, 0)
const B := Vector2i(4, 0)

var _everywhere := func(c: Vector2i) -> bool: return Rect2i(-1, -1, 8, 4).has_point(c)
var _nobody := func(_c: Vector2i) -> bool: return true


func test_walks_to_the_next_stop() -> void:
	var plan := StrollPlan.new([A, B] as Array[Vector2i])
	plan.choose_next()
	var cell := A
	for i in 4:
		cell += plan.next_step(cell, _everywhere, _nobody)
	assert_eq(cell, B)
	assert_true(plan.has_arrived(cell))
	assert_eq(plan.next_step(cell, _everywhere, _nobody), Vector2i.ZERO)


func test_goes_around_walls() -> void:
	var path := StrollPlan.find_path(A, B, func(c: Vector2i) -> bool: return _everywhere.call(c) and c != Vector2i(2, 0))
	assert_eq(path.size(), 6)
	assert_eq(path.back(), B)
	assert_false(path.has(Vector2i(2, 0)))


func test_gives_way_when_someone_stands_in_the_way() -> void:
	var plan := StrollPlan.new([A, B] as Array[Vector2i])
	plan.choose_next()
	var cell := A + plan.next_step(A, _everywhere, _nobody)
	for i in StrollPlan.PATIENCE:
		assert_eq(plan.next_step(cell, _everywhere, func(_c: Vector2i) -> bool: return false), Vector2i.ZERO)
	assert_eq(cell + plan.next_step(cell, _everywhere, _nobody), A, "zawraca")


func test_unreachable_stop_is_skipped() -> void:
	var plan := StrollPlan.new([A, Vector2i(50, 50)] as Array[Vector2i])
	plan.choose_next()
	assert_eq(plan.next_step(A, _everywhere, _nobody), Vector2i.ZERO)
	assert_eq(plan.stop, 0)


func test_one_stop_means_standing() -> void:
	assert_false(StrollPlan.new([A] as Array[Vector2i]).walks())
	assert_false(StrollPlan.new([] as Array[Vector2i]).walks())
