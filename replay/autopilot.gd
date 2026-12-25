class_name Autopilot
extends RefCounted
## Plays a round without a player, to record replays and to drive tests.


## The controls that serve, then keep the paddle under the ball. `aim` is where on the paddle the
## ball should land: -1 is the left edge, 0 the middle and 1 the right edge.
static func follow(played: Round, aim: float) -> int:
	if played.phase == Round.Phase.SERVING:
		return Round.Held.LAUNCH
	return _towards(played, played.ball.get_center().x - aim * played.paddle.size.x / 2.0)


## The controls that serve, then keep the paddle away from the ball.
static func dodge(played: Round) -> int:
	if played.phase == Round.Phase.SERVING:
		return Round.Held.LAUNCH
	var is_ball_left := played.ball.get_center().x < Field.SIZE.x / 2.0
	return _towards(played, float(Field.SIZE.x) if is_ball_left else 0.0)


static func _towards(played: Round, target: float) -> int:
	var gap := target - played.paddle.get_center().x
	if absf(gap) < Round.PADDLE_SPEED:
		return 0
	return Round.Held.RIGHT if gap > 0 else Round.Held.LEFT
