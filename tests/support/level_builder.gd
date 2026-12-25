class_name LevelBuilder
extends RefCounted
## Builds levels for tests from rows drawn as in a level file: "." is empty, "#" solid, "1" to "3"
## a brick that many hits break.


static func from_rows(rows: Array[String]) -> Level:
	var level := Level.new()
	level.ball_speed = 4 * Field.UNIT
	level.paddle_width = 80 * Field.UNIT
	for row in rows.size():
		for column in rows[row].length():
			var cell := rows[row][column]
			if cell != ".":
				level.bricks.append(Brick.new(column, row, cell.to_int()))
	return level
