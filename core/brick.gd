class_name Brick
extends RefCounted
## One brick of a level: where it stands and how many hits break it. A round never changes it.

## The hits of a solid brick, which never breaks.
const SOLID := 0

## Its rectangle on the field, in units.
var rect: Rect2i
## The hits that break it, or SOLID.
var strength: int


func _init(column: int, row: int, brick_strength: int) -> void:
	rect = Field.cell_rect(column, row)
	strength = brick_strength


## Whether the brick never breaks.
func is_solid() -> bool:
	return strength == SOLID
