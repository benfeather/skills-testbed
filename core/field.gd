class_name Field
extends RefCounted
## The playing field's fixed geometry, in units: whole hundredths of a pixel, so the simulation is
## integer arithmetic and plays the same on every machine.

## Units in one pixel.
const UNIT := 100
## The field, whose left, top and right edges are walls and whose bottom edge is open.
const SIZE := Vector2i(640 * UNIT, 480 * UNIT)
## One brick, which fills one cell of the grid.
const BRICK_SIZE := Vector2i(48 * UNIT, 16 * UNIT)
## The top left corner of the grid's first cell.
const GRID_ORIGIN := Vector2i(32 * UNIT, 48 * UNIT)
## The ball, a square.
const BALL_SIZE := Vector2i(8 * UNIT, 8 * UNIT)
## The paddle's top edge.
const PADDLE_TOP := 448 * UNIT
## The paddle's height; its width is the level's.
const PADDLE_HEIGHT := 10 * UNIT


## The rectangle of the grid cell at a column and row, both counted from 0.
static func cell_rect(column: int, row: int) -> Rect2i:
	return Rect2i(GRID_ORIGIN + Vector2i(column, row) * BRICK_SIZE, BRICK_SIZE)
