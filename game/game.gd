extends Node2D
## The playable game: feeds the keyboard to a round, one step per physics tick, and moves through
## the pack's levels. Each finished round is saved as a replay in user://last.replay.

const PACK := "res://packs/main.slatepack"
const LAST_REPLAY := "user://last.replay"

var _levels: Array[Level]
var _level_index := 0
var _round: Round
var _replay: Replay

@onready var _board: Board = $Board


func _ready() -> void:
	var pack := LevelPack.open(PACK)
	if pack.error:
		push_error(pack.error)
		set_physics_process(false)
		return
	_levels = pack.levels
	_start_round()


func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed(&"pause"):
		toggle_pause()
		return
	if _round.is_over():
		if Input.is_action_just_pressed(&"launch"):
			_start_round()
		return
	var held := _held_controls()
	_replay.add_step(held)
	_round.step(held)
	if _round.is_over():
		_save_replay()
		if _round.phase == Round.Phase.WON:
			_level_index = (_level_index + 1) % _levels.size()


## Stops the round where it stands, or lets a stopped one go on.
func toggle_pause() -> void:
	if _round.is_over():
		return
	var tree := get_tree()
	tree.paused = not tree.paused
	_board.is_paused = tree.paused


func _start_round() -> void:
	var level := _levels[_level_index]
	_replay = Replay.new()
	_replay.level_id = level.id
	_replay.seed_value = randi()
	_round = Round.new(level, _replay.seed_value)
	_board.show_round(level, _round)


func _held_controls() -> int:
	var held := 0
	if Input.is_action_pressed(&"move_left"):
		held |= Round.Held.LEFT
	if Input.is_action_pressed(&"move_right"):
		held |= Round.Held.RIGHT
	if Input.is_action_just_pressed(&"launch"):
		held |= Round.Held.LAUNCH
	return held


func _save_replay() -> void:
	var file := FileAccess.open(LAST_REPLAY, FileAccess.WRITE)
	if file == null:
		push_warning("could not save %s" % LAST_REPLAY)
		return
	file.store_string(_replay.to_text(_round))
