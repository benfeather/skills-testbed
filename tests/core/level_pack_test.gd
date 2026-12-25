extends GutTest
## What the game accepts as a pack, and the levels it reads from one.

const SAMPLE := "res://tests/contract/sample.slatepack"


func test_a_pack_the_tool_wrote_gives_its_levels() -> void:
	var pack := LevelPack.open(SAMPLE)
	assert_eq(pack.error, "")
	assert_eq(pack.levels.size(), 1)
	var level := pack.find("sample")
	assert_eq(level.title, "Contract sample")
	# 180 pixels per second is 3 pixels per step
	assert_eq(level.ball_speed, 3 * Field.UNIT)
	assert_eq(level.paddle_width, 64 * Field.UNIT)
	assert_eq(level.bricks.size(), 3)
	assert_true(level.bricks[0].is_solid())
	assert_eq(level.bricks[1].strength, 3)
	assert_eq(level.bricks[1].rect.end, Vector2i(608, 64) * Field.UNIT)
	assert_eq(level.bricks[2].rect.position, Vector2i(80, 64) * Field.UNIT)


func test_an_unknown_level_is_not_found() -> void:
	assert_null(LevelPack.open(SAMPLE).find("nowhere"))


func test_a_pack_changed_by_hand_is_refused() -> void:
	var text := FileAccess.get_file_as_string(SAMPLE)
	_assert_refused(LevelPack.parse(text.replace("300", "301")), "checksum")


func test_a_pack_of_another_version_is_refused() -> void:
	var text := FileAccess.get_file_as_string(SAMPLE)
	_assert_refused(
		LevelPack.parse(text.replace("slatebreak-pack 1", "slatebreak-pack 2")), "version"
	)


func test_a_file_that_is_no_pack_is_refused() -> void:
	_assert_refused(LevelPack.parse(""), "not a level pack")
	_assert_refused(LevelPack.open("res://levels/01-first-light.json"), "not a level pack")
	_assert_refused(LevelPack.open("res://packs/missing.slatepack"), "no pack")


func _assert_refused(pack: LevelPack, reason: String) -> void:
	assert_string_contains(pack.error, reason)
	assert_eq(pack.levels.size(), 0)
