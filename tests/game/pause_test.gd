extends GutTest
## Pausing the playable scene.

const GAME: PackedScene = preload("res://game/game.tscn")


func test_a_pause_stops_the_round_and_a_second_lets_it_go_on() -> void:
	var game := GAME.instantiate()
	add_child_autofree(game)
	game.call("toggle_pause")
	assert_true(get_tree().paused)
	game.call("toggle_pause")
	assert_false(get_tree().paused)


func test_the_board_says_that_the_round_is_paused() -> void:
	var game := GAME.instantiate()
	add_child_autofree(game)
	var board: Board = game.get_node("Board")
	assert_false(board.is_paused)
	game.call("toggle_pause")
	assert_true(board.is_paused)
	game.call("toggle_pause")
	assert_false(board.is_paused)
