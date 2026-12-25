class_name LevelPack
extends RefCounted
## The levels of one pack file, in play order. A file the levels tool did not write, or one changed
## since, is refused: it gives no levels, and `error` says why. docs/level-format.md is the format.

## The first word of a pack's header line.
const MAGIC := "slatebreak-pack"
## The only format version this game reads.
const VERSION := "1"

## Why the pack was refused, or an empty string.
var error := ""
## The pack's levels, in play order.
var levels: Array[Level] = []


## Reads the pack at `path`.
static func open(path: String) -> LevelPack:
	if not FileAccess.file_exists(path):
		return _refused("there is no pack at %s" % path)
	return parse(FileAccess.get_file_as_string(path))


## Reads a pack from its text.
static func parse(text: String) -> LevelPack:
	var header_end := text.find("\n")
	var header := text.left(maxi(header_end, 0)).split(" ")
	if header.size() != 3 or header[0] != MAGIC:
		return _refused("this is not a level pack")
	if header[1] != VERSION:
		return _refused("the pack's version is %s, not %s" % [header[1], VERSION])
	var body := text.substr(header_end + 1)
	if header[2] != body.sha256_text():
		return _refused("the pack's checksum does not match: pack the levels again")
	var pack := LevelPack.new()
	var content: Dictionary = JSON.parse_string(body)
	for entry: Dictionary in content["levels"]:
		pack.levels.append(_level(entry))
	return pack


## The level named `id`, or null.
func find(id: String) -> Level:
	for level in levels:
		if level.id == id:
			return level
	return null


static func _refused(reason: String) -> LevelPack:
	var pack := LevelPack.new()
	pack.error = reason
	return pack


static func _level(entry: Dictionary) -> Level:
	var level := Level.new()
	level.id = entry["id"]
	level.title = entry["title"]
	level.ball_speed = entry["ballSpeed"]
	level.paddle_width = entry["paddleWidth"]
	for cell: Array in entry["bricks"]:
		var column: int = cell[0]
		var row: int = cell[1]
		var strength: int = cell[2]
		level.bricks.append(Brick.new(column, row, strength))
	return level
