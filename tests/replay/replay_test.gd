extends GutTest
## The shipped replays, played on the shipped pack.

const REPLAYS := "res://replays"


func test_every_shipped_replay_ends_as_it_did_when_recorded() -> void:
	var pack := LevelPack.open("res://packs/main.slatepack")
	var files := DirAccess.get_files_at(REPLAYS)
	assert_gt(files.size(), 0)
	for file in files:
		var replay := Replay.open(REPLAYS.path_join(file))
		var played := replay.play(pack.find(replay.level_id))
		# As sorted JSON text, which a failure prints whole
		var state: Variant = JSON.parse_string(JSON.stringify(Replay.final_state(played)))
		assert_eq(JSON.stringify(state), JSON.stringify(replay.recorded_state), file)


func test_a_saved_replay_plays_as_the_round_it_recorded() -> void:
	var level := LevelBuilder.from_rows(["..22222222..", "...111111..."])
	var replay := Replay.new()
	replay.level_id = "scratch"
	replay.seed_value = 11
	var live := Round.new(level, replay.seed_value)
	for step in 900:
		var held := Autopilot.follow(live, 0.5 if step % 2 == 0 else -0.5)
		replay.add_step(held)
		live.step(held)
	var path := "res://.tmp/saved.replay"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(replay.to_text(live))
	file.close()
	var reopened := Replay.open(path)
	assert_eq(reopened.level_id, "scratch")
	var played := reopened.play(level)
	assert_eq(Replay.final_state(played), Replay.final_state(live))
	assert_eq(Replay.counters(played), Replay.counters(live))


func test_a_saved_replay_keeps_its_lap() -> void:
	var level := LevelBuilder.from_rows(["..22222222.."])
	var replay := Replay.new()
	replay.lap = 2
	var live := Round.new(level, replay.seed_value, replay.lap)
	for _step in 300:
		var held := Autopilot.follow(live, 0.3)
		replay.add_step(held)
		live.step(held)
	var path := "res://.tmp/lap.replay"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(replay.to_text(live))
	file.close()
	assert_eq(Replay.final_state(Replay.open(path).play(level)), Replay.final_state(live))
