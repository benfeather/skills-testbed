extends GutTest
## The most points a level can give.


func test_par_breaks_the_strongest_bricks_last_in_one_chain() -> void:
	var one := _par("1")
	assert_gt(one, 0)
	assert_eq(_par("11"), one + 2 * one)
	assert_eq(_par("312"), one + 2 * 2 * one + 3 * 3 * one)


func test_a_solid_brick_adds_nothing() -> void:
	assert_eq(_par("1#2#"), _par("12"))


func _par(row: String) -> int:
	return Par.of(LevelBuilder.from_rows([row]))
