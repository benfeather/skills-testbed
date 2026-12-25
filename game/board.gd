class_name Board
extends Node2D
## Draws one round: its field, bricks, paddle, ball and score line. It only reads the round.

const _BACKGROUND := Color("14181f")
const _SOLID := Color("5b6472")
## A brick's colour by the hits it still takes, from 1.
const _BRICKS: Array[Color] = [Color("58b09c"), Color("e0a458"), Color("c8553d")]
const _PADDLE := Color("d9e2ec")
const _BALL := Color("ffffff")
const _FONT_SIZE := 16

## Whether the round is stopped, which the board says over it.
var is_paused := false

var _level: Level
var _round: Round


## Shows `played`, a round of `level`, from now on.
func show_round(level: Level, played: Round) -> void:
	_level = level
	_round = played


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if _round == null:
		return
	_draw_units(Rect2i(Vector2i.ZERO, Field.SIZE), _BACKGROUND)
	for index in _level.bricks.size():
		if _round.is_standing(index):
			_draw_brick(index)
	_draw_units(_round.paddle, _PADDLE)
	_draw_units(_round.ball, _BALL)
	var status := (
		"%s    score %d    balls %d    bricks %d"
		% [_level.title, _round.score, _round.lives, _round.bricks_left]
	)
	_draw_text(status, 24)
	if is_paused:
		_draw_text("paused: P to go on", 400)
		return
	match _round.phase:
		Round.Phase.SERVING:
			_draw_text("arrows move, space launches", 400)
		Round.Phase.WON:
			_draw_text("level clear: space for the next", 400)
		Round.Phase.LOST:
			_draw_text("out of balls: space to try again", 400)


func _draw_brick(index: int) -> void:
	var brick := _level.bricks[index]
	var colour := _SOLID if brick.is_solid() else _BRICKS[_round.hits_left(index) - 1]
	_draw_units(brick.rect.grow(-Field.UNIT), colour)


func _draw_units(rect: Rect2i, colour: Color) -> void:
	draw_rect(Rect2(Vector2(rect.position) / Field.UNIT, Vector2(rect.size) / Field.UNIT), colour)


func _draw_text(text: String, height: float) -> void:
	var font := ThemeDB.fallback_font
	var width := float(Field.SIZE.x) / Field.UNIT
	draw_string(font, Vector2(0, height), text, HORIZONTAL_ALIGNMENT_CENTER, width, _FONT_SIZE)
