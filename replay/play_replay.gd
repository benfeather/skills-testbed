extends SceneTree
## Plays a replay headless and prints its final state and counters as one line of JSON:
## `-s res://replay/play_replay.gd -- REPLAY [PACK]`.

const DEFAULT_PACK := "res://packs/main.slatepack"


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.is_empty():
		_fail("name a replay file")
		return
	var pack := LevelPack.open(arguments[1] if arguments.size() > 1 else DEFAULT_PACK)
	if pack.error:
		_fail(pack.error)
		return
	var replay := Replay.open(arguments[0])
	if replay == null:
		quit(1)
		return
	var level := pack.find(replay.level_id)
	if level == null:
		_fail("the pack has no level %s" % replay.level_id)
		return
	var played := replay.play(level)
	print(
		JSON.stringify(
			{"state": Replay.final_state(played), "counters": Replay.counters(played)}, "", false
		)
	)
	quit()


func _fail(reason: String) -> void:
	push_error(reason)
	quit(1)
