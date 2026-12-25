extends GutTest
## A round's rules, seen as a player sees them: controls go in, and the public state comes out.

## More steps than any test's play needs, so a broken rule fails rather than hangs.
const STEP_LIMIT := 20000
## A level that can't be won, as solid bricks shut its one breakable brick off, for long rallies.
const ENDLESS: Array[String] = ["1...........", "############"]
const FULL_ROW := "111111111111"
const SOLID_ROW := "############"


func test_a_serve_holds_the_ball_on_the_paddle_until_the_launch() -> void:
	var played := _round([FULL_ROW])
	_hold(played, Round.Held.RIGHT, 20)
	assert_eq(played.phase, Round.Phase.SERVING)
	assert_eq(played.ball.end.y, played.paddle.position.y)
	assert_almost_eq(played.ball.get_center().x, played.paddle.get_center().x, 1)
	var rest_height := played.ball.position.y
	_hold(played, Round.Held.LAUNCH, 1)
	_hold(played, 0, 5)
	assert_eq(played.phase, Round.Phase.IN_PLAY)
	assert_lt(played.ball.position.y, rest_height)


func test_the_paddle_moves_both_ways_and_stops_at_the_walls() -> void:
	var played := _round([FULL_ROW])
	var start := played.paddle.position.x
	_hold(played, Round.Held.LEFT | Round.Held.RIGHT, 5)
	assert_eq(played.paddle.position.x, start, "opposite controls cancel")
	_hold(played, Round.Held.LEFT, 300)
	assert_eq(played.paddle.position.x, 0)
	_hold(played, Round.Held.RIGHT, 300)
	assert_eq(played.paddle.end.x, Field.SIZE.x)


func test_the_seed_decides_the_launch() -> void:
	var landings := {}
	for seed_value in 5:
		var played := Round.new(LevelBuilder.from_rows([FULL_ROW]), seed_value)
		_hold(played, Round.Held.LAUNCH, 1)
		_hold(played, 0, 20)
		landings[played.ball.position] = true
	assert_gt(landings.size(), 1)


func test_the_ball_stays_in_the_field_and_never_enters_or_skips_a_brick() -> void:
	var level := LevelBuilder.from_rows(["22#....#..22", "..11####11..", "#..222222..#"])
	var played := Round.new(level, 5)
	var walls := Rect2i(Vector2i.ZERO, Field.SIZE)
	var faults := 0
	for step in 4000:
		var start := played.ball.position
		var lives := played.lives
		played.step(Autopilot.follow(played, sin(step / 300.0) * 0.9))
		if not walls.encloses(played.ball):
			faults += 1
		if played.lives == lives and start.distance_to(played.ball.position) > Field.BALL_SIZE.x:
			faults += 1
		for index in level.bricks.size():
			if played.is_standing(index) and level.bricks[index].rect.intersects(played.ball):
				faults += 1
	assert_eq(faults, 0)
	assert_lt(played.bricks_left, 14, "the ball reached the bricks")


func test_a_brick_takes_one_hit_at_a_time_and_falls_at_its_last() -> void:
	var level := LevelBuilder.from_rows(["333333333333"])
	var played := Round.new(level, 1)
	var hits_seen: Array[Array] = []
	for index in level.bricks.size():
		hits_seen.append([played.hits_left(index)])
	for _step in STEP_LIMIT:
		if played.bricks_left < level.bricks.size():
			break
		played.step(Autopilot.follow(played, 0.0))
		for index in level.bricks.size():
			if played.hits_left(index) != hits_seen[index][-1]:
				hits_seen[index].append(played.hits_left(index))
	var fallen := range(level.bricks.size()).filter(
		func(index: int) -> bool: return not played.is_standing(index)
	)
	assert_eq(fallen.size(), 1)
	if fallen.size() == 1:
		assert_eq(hits_seen[fallen[0]], [3, 2, 1, 0])


func test_a_solid_brick_never_breaks_and_is_not_needed_to_win() -> void:
	var level := LevelBuilder.from_rows(["............", SOLID_ROW, FULL_ROW])
	var played := Round.new(level, 2)
	assert_eq(played.bricks_left, FULL_ROW.length())
	_play_out(played)
	assert_eq(played.phase, Round.Phase.WON)
	assert_true(played.is_standing(0))
	var endless := _round(ENDLESS)
	_hold(endless, Round.Held.LAUNCH, 1)
	_hold(endless, 0, 100)
	assert_eq(endless.score, 0)


func test_the_paddle_sends_the_ball_to_the_side_it_lands_on() -> void:
	var played := _round(ENDLESS)
	_hold(played, Round.Held.LAUNCH, 10)
	var drifts := {}
	for _step in 3000:
		played.step(Autopilot.follow(played, sin(played.steps / 200.0) * 0.9))
		if played.ball.end.y != played.paddle.position.y:
			continue
		var landed := played.ball.get_center().x
		var offset := landed - played.paddle.get_center().x
		played.step(0)
		var drift := played.ball.get_center().x - landed
		if landed > 100 * Field.UNIT and landed < Field.SIZE.x - 100 * Field.UNIT:
			drifts[offset] = drift
			# Under a pixel from the middle the ball may rise straight
			if absi(offset) >= Field.UNIT:
				assert_eq(signi(drift), signi(offset), "landed %d from the middle" % offset)
	var offsets: Array = drifts.keys()
	assert_gt(offsets.size(), 3, "the rally held returns away from the walls")
	offsets.sort_custom(func(a: int, b: int) -> bool: return absi(a) < absi(b))
	var least: int = drifts[offsets[0]]
	var most: int = drifts[offsets[-1]]
	assert_lt(absi(least), absi(most), "farther out sends it wider")


func test_each_brick_of_a_chain_scores_more_until_the_paddle_ends_it() -> void:
	var played := _round([FULL_ROW, "............", "............", FULL_ROW])
	var flights: Array[Array] = [[]]
	for _step in STEP_LIMIT:
		if played.is_over():
			break
		var score := played.score
		var was_falling := played.ball.end.y >= played.paddle.position.y
		played.step(Autopilot.follow(played, sin(played.steps / 200.0) * 0.8))
		if was_falling and not flights[-1].is_empty():
			flights.append([])
		if played.score > score:
			flights[-1].append(played.score - score)
	var longest: Array = flights.reduce(
		func(best: Array, flight: Array) -> Array:
			return flight if flight.size() > best.size() else best
	)
	assert_gt(longest.size(), 1, "the play held a chain")
	assert_gt(longest[1], longest[0])
	for flight in flights:
		if not flight.is_empty():
			assert_eq(flight[0], flights[0][0], "every chain starts at the same points")


func test_a_stronger_brick_scores_more() -> void:
	assert_gt(_first_score("333333333333"), _first_score(FULL_ROW))


func test_the_ball_speeds_up_in_a_rally_and_slows_at_the_next_serve() -> void:
	var played := _round(ENDLESS)
	var first := _speed_after_launch(played)
	for _step in 1500:
		played.step(Autopilot.follow(played, 0.0))
	var rallied := _step_length(played)
	assert_eq(played.lives, Round.START_LIVES)
	assert_gt(rallied, first)
	_miss(played)
	assert_almost_eq(_speed_after_launch(played), first, 2.0)


func test_a_missed_ball_costs_a_life_and_the_last_one_loses() -> void:
	var played := _round([FULL_ROW])
	_miss(played)
	assert_eq(played.lives, Round.START_LIVES - 1)
	assert_eq(played.phase, Round.Phase.SERVING)
	for _step in STEP_LIMIT:
		played.step(Autopilot.dodge(played))
	assert_eq(played.phase, Round.Phase.LOST)
	assert_eq(played.lives, 0)


func test_a_finished_round_stands_still() -> void:
	var played := _round([FULL_ROW])
	_play_out(played)
	assert_eq(played.phase, Round.Phase.WON)
	assert_eq(played.bricks_left, 0)
	var state := Replay.final_state(played)
	var counters := Replay.counters(played)
	_hold(played, Round.Held.LEFT | Round.Held.LAUNCH, 10)
	assert_eq(Replay.final_state(played), state)
	assert_eq(Replay.counters(played), counters)


func test_the_counters_count_the_steps_and_grow_with_the_work() -> void:
	var played := _round([FULL_ROW])
	_hold(played, Round.Held.LAUNCH, 10)
	var tests_early := played.collision_tests
	_hold(played, 0, 30)
	assert_eq(played.steps, 40)
	assert_gt(played.collision_tests, tests_early)


func test_each_lap_serves_the_ball_a_tenth_faster() -> void:
	var level := LevelBuilder.from_rows([FULL_ROW])
	var served: Array[float] = []
	for lap in 3:
		var played := Round.new(level, 3, lap)
		_hold(played, Round.Held.LAUNCH, 1)
		var before := played.ball.position
		_hold(played, 0, 1)
		served.append(Vector2(played.ball.position - before).length())
	assert_almost_eq(served[1] / served[0], 1.1, 0.01)
	assert_almost_eq(served[2] / served[0], 1.2, 0.01)


func _round(rows: Array[String]) -> Round:
	return Round.new(LevelBuilder.from_rows(rows), 1)


func _hold(played: Round, held: int, steps: int) -> void:
	for _step in steps:
		played.step(held)


## Plays with the autopilot, sweeping its aim over the paddle, until the round is over.
func _play_out(played: Round) -> void:
	for _step in STEP_LIMIT:
		if played.is_over():
			return
		played.step(Autopilot.follow(played, sin(played.steps / 200.0) * 0.9))


func _miss(played: Round) -> void:
	var lives := played.lives
	for _step in STEP_LIMIT:
		if played.lives < lives:
			return
		played.step(Autopilot.dodge(played))


func _first_score(row: String) -> int:
	var played := _round([row])
	for _step in STEP_LIMIT:
		if played.score > 0:
			break
		played.step(Autopilot.follow(played, 0.0))
	return played.score


func _speed_after_launch(played: Round) -> float:
	_hold(played, Round.Held.LAUNCH, 1)
	return _step_length(played)


## The distance the ball covers in one step, the longest of a few so a bounce doesn't shorten it.
func _step_length(played: Round) -> float:
	var longest := 0.0
	for _step in 5:
		var start := played.ball.position
		played.step(Autopilot.follow(played, 0.0))
		longest = maxf(longest, Vector2(played.ball.position - start).length())
	return longest
