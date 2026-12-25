class_name Level
extends RefCounted
## One level as a pack holds it: what a round needs to start.

## The name replays refer to it by.
var id: String
## The name the player sees.
var title: String
## The ball's speed at a serve, in units per step.
var ball_speed: int
## The paddle's width, in units.
var paddle_width: int
## Every brick, in reading order.
var bricks: Array[Brick] = []
