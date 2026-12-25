extends SceneTree
## Records a replay with the autopilot, which lets every sixth ball fall:
## `-s res://scripts/record_replay.gd -- LEVEL SEED STEPS OUT`.

## Where on the paddle each return lands, in turn, so the ball crosses the whole field.
const AIMS: Array[float] = [0.6, -0.3, 0.1, -0.7, 0.4]


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	var replay := Replay.new()
	replay.level_id = arguments[0]
	replay.seed_value = arguments[1].to_int()
	var level := LevelPack.open("res://packs/main.slatepack").find(replay.level_id)
	var played := Round.new(level, replay.seed_value)
	var returns := 0
	var was_low := false
	for _step in arguments[2].to_int():
		var is_low := played.ball.end.y > Field.PADDLE_TOP - Field.BALL_SIZE.y
		if was_low and not is_low:
			returns += 1
		was_low = is_low
		var held := Autopilot.follow(played, AIMS[returns % AIMS.size()])
		if returns % 6 == 5:
			held = Autopilot.dodge(played)
		replay.add_step(held)
		played.step(held)
	var file := FileAccess.open(arguments[3], FileAccess.WRITE)
	file.store_string(replay.to_text(played))
	print(JSON.stringify(Replay.final_state(played), "", false))
	quit()
