class_name Par
extends RefCounted
## What a score is held against: the most points a level can give, all of its bricks broken in one
## chain.

const _POINTS := 10
const _TOP_MULTIPLIER := 5


## The par of `level`.
static func of(level: Level) -> int:
	var strengths := level.bricks.map(func(brick: Brick) -> int: return brick.strength)
	# The strongest last, where the chain multiplies them most
	strengths.sort()
	var points := 0
	var broken := 0
	for strength: int in strengths:
		if strength != Brick.SOLID:
			broken += 1
			points += _POINTS * strength * mini(broken, _TOP_MULTIPLIER)
	return points
