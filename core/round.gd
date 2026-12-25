class_name Round
extends RefCounted
## One play of one level: the deterministic simulation. Each step() advances it by one fixed step of
## 1/60 s under the controls held, so a level, a seed and the controls of every step give one result.

## Where the round stands. SERVING holds the ball on the paddle until a launch.
enum Phase { SERVING, IN_PLAY, WON, LOST }
## The controls a player may hold during a step, combined as bit flags.
enum Held { LEFT = 1, RIGHT = 2, LAUNCH = 4 }

## The lives a round starts with.
const START_LIVES := 3
## What each lap of the levels adds to the ball's speed at a serve, in percent.
const LAP_GAIN := 10
## The paddle's speed, in units per step.
const PADDLE_SPEED := 6 * Field.UNIT
## What each paddle bounce adds to the ball's speed, in units per step.
const SPEED_GAIN := 10
## The ball's top speed, in units per step: less than its size, so it never skips over a brick.
const MAX_BALL_SPEED := 7 * Field.UNIT
## The points for each hit a broken brick took, before the chain multiplies them.
const HIT_POINTS := 10
## The longest chain that still raises the multiplier.
const MAX_CHAIN := 5
## The sideways share of the ball's speed off the paddle's very edge, in percent.
const EDGE_STEER := 85
## The widest sideways share of the ball's speed at a launch, in percent.
const LAUNCH_SPREAD := 50

## Where the round stands.
var phase := Phase.SERVING
## The points scored.
var score := 0
## The balls left, the one in play included.
var lives := START_LIVES
## The breakable bricks still standing.
var bricks_left := 0
## The bricks broken since the ball last left the paddle.
var chain := 0
## The ball's rectangle, in units.
var ball := Rect2i(Vector2i.ZERO, Field.BALL_SIZE)
## The paddle's rectangle, in units.
var paddle: Rect2i
## Counter: the steps simulated. A finished round simulates none.
var steps := 0
## Counter: the times the ball was tested against a brick or the paddle.
var collision_tests := 0

var _bricks: Array[Brick]
var _hits_left := PackedInt32Array()
var _serve_speed: int
var _speed: int
var _velocity := Vector2i.ZERO
var _random := RandomNumberGenerator.new()


func _init(level: Level, seed_value: int, lap := 0) -> void:
	_random.seed = seed_value
	_bricks = level.bricks
	for brick in _bricks:
		_hits_left.append(brick.strength)
		if not brick.is_solid():
			bricks_left += 1
	var lapped := roundi(level.ball_speed * (100 + LAP_GAIN * lap) / 100.0)
	_serve_speed = mini(lapped, MAX_BALL_SPEED)
	var paddle_size := Vector2i(level.paddle_width, Field.PADDLE_HEIGHT)
	paddle = Rect2i(Vector2i((Field.SIZE.x - paddle_size.x) >> 1, Field.PADDLE_TOP), paddle_size)
	_serve()


## Advances the round by one step with `held`, the Held flags of that step.
func step(held: int) -> void:
	if is_over():
		return
	steps += 1
	_move_paddle(held)
	if phase == Phase.SERVING:
		_rest_ball_on_paddle()
		if held & Held.LAUNCH:
			_launch()
		return
	_move_ball_sideways()
	if not is_over():
		_move_ball_vertically()


## Whether the round is won or lost.
func is_over() -> bool:
	return phase == Phase.WON or phase == Phase.LOST


## The hits left to break the brick at `index` of the level's bricks: 0 once broken.
func hits_left(index: int) -> int:
	return _hits_left[index]


## Whether the brick at `index` of the level's bricks still stands.
func is_standing(index: int) -> bool:
	return _bricks[index].is_solid() or _hits_left[index] > 0


func _serve() -> void:
	phase = Phase.SERVING
	chain = 0
	_speed = _serve_speed
	_velocity = Vector2i.ZERO
	_rest_ball_on_paddle()


func _rest_ball_on_paddle() -> void:
	ball.position.x = paddle.position.x + ((paddle.size.x - ball.size.x) >> 1)
	ball.position.y = paddle.position.y - ball.size.y


func _launch() -> void:
	phase = Phase.IN_PLAY
	_aim_up(_random.randi_range(-LAUNCH_SPREAD, LAUNCH_SPREAD))


## Sends the ball up at its full speed, `share` percent of it sideways.
func _aim_up(share: int) -> void:
	_velocity.x = roundi(_speed * share / 100.0)
	_velocity.y = -roundi(sqrt(_speed * _speed - _velocity.x * _velocity.x))


func _move_paddle(held: int) -> void:
	var direction := 0
	if held & Held.LEFT:
		direction -= 1
	if held & Held.RIGHT:
		direction += 1
	var wanted := paddle.position.x + direction * PADDLE_SPEED
	paddle.position.x = clampi(wanted, 0, Field.SIZE.x - paddle.size.x)


func _move_ball_sideways() -> void:
	ball.position.x += _velocity.x
	var farthest := Field.SIZE.x - ball.size.x
	if ball.position.x < 0 or ball.position.x > farthest:
		ball.position.x = clampi(ball.position.x, 0, farthest)
		_velocity.x = -_velocity.x
	var struck := _struck_brick()
	if struck < 0:
		return
	var rect := _bricks[struck].rect
	ball.position.x = rect.position.x - ball.size.x if _velocity.x > 0 else rect.end.x
	_velocity.x = -_velocity.x
	_damage(struck)


func _move_ball_vertically() -> void:
	var was_above_paddle := ball.end.y <= paddle.position.y
	ball.position.y += _velocity.y
	if ball.position.y < 0:
		ball.position.y = 0
		_velocity.y = -_velocity.y
	var struck := _struck_brick()
	if struck >= 0:
		var rect := _bricks[struck].rect
		ball.position.y = rect.position.y - ball.size.y if _velocity.y > 0 else rect.end.y
		_velocity.y = -_velocity.y
		_damage(struck)
	elif was_above_paddle and _touches(paddle):
		_bounce_off_paddle()
	elif ball.position.y >= Field.SIZE.y:
		_lose_ball()


func _bounce_off_paddle() -> void:
	ball.position.y = paddle.position.y - ball.size.y
	chain = 0
	_speed = mini(_speed + SPEED_GAIN, MAX_BALL_SPEED)
	var offset := ball.get_center().x - paddle.get_center().x
	var reach := (paddle.size.x + ball.size.x) >> 1
	_aim_up(roundi(EDGE_STEER * offset / float(reach)))


func _lose_ball() -> void:
	lives -= 1
	if lives == 0:
		phase = Phase.LOST
	else:
		_serve()


## The standing brick the ball overlaps most, or -1. The first in the level's order wins a tie.
func _struck_brick() -> int:
	var struck := -1
	var widest := 0
	for index in _bricks.size():
		if not is_standing(index) or not _touches(_bricks[index].rect):
			continue
		var overlap := ball.intersection(_bricks[index].rect).get_area()
		if overlap > widest:
			widest = overlap
			struck = index
	return struck


func _touches(rect: Rect2i) -> bool:
	collision_tests += 1
	return ball.intersects(rect)


func _damage(index: int) -> void:
	if _bricks[index].is_solid():
		return
	_hits_left[index] -= 1
	if _hits_left[index] > 0:
		return
	bricks_left -= 1
	chain += 1
	score += HIT_POINTS * _bricks[index].strength * mini(chain, MAX_CHAIN)
	if bricks_left == 0:
		phase = Phase.WON
