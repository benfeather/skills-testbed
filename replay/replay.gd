class_name Replay
extends RefCounted
## A recorded round: a level, a seed and the controls held on every step, with the state they led to
## when recorded. docs/replay-format.md is the file format.

const _CONTROLS: Dictionary[String, int] = {
	"left": Round.Held.LEFT,
	"right": Round.Held.RIGHT,
	"launch": Round.Held.LAUNCH,
}

## The id of the level played.
var level_id := ""
## The round's seed.
var seed_value := 0
## The laps of the levels made before the round.
var lap := 0
## The final state when recorded, as final_state() gives it; empty if the file holds none.
var recorded_state := {}

## The controls held on each step, in order.
var _held := PackedInt32Array()


## Reads the replay file at `path`, or null, with an error logged, when it holds none.
static func open(path: String) -> Replay:
	var content: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not content is Dictionary:
		push_error("there is no replay at %s" % path)
		return null
	var fields: Dictionary = content
	var replay := Replay.new()
	replay.level_id = fields["level"]
	replay.seed_value = fields["seed"]
	replay.lap = fields.get("lap", 0)
	replay.recorded_state = fields.get("final", {})
	var inputs: String = fields["inputs"]
	for run in inputs.split(", ", false):
		var parts := run.split(" ")
		var held := 0
		for control in _CONTROLS:
			if control in parts[1].split("+"):
				held |= _CONTROLS[control]
		for _step in parts[0].to_int():
			replay.add_step(held)
	return replay


## A finished or running round's outcome, as plain values: what two plays are compared by.
static func final_state(played: Round) -> Dictionary:
	var phase_name: String = Round.Phase.find_key(played.phase)
	return {
		"phase": phase_name.to_lower(),
		"score": played.score,
		"lives": played.lives,
		"bricks_left": played.bricks_left,
		"ball": [played.ball.position.x, played.ball.position.y],
	}


## The work a round's simulation did.
static func counters(played: Round) -> Dictionary:
	return {"steps": played.steps, "collision_tests": played.collision_tests}


## Records the controls held on the next step.
func add_step(held: int) -> void:
	_held.append(held)


## Plays every recorded step on `level` and returns the round as they leave it.
func play(level: Level) -> Round:
	var played := Round.new(level, seed_value, lap)
	for held in _held:
		played.step(held)
	return played


## The replay's file text, with `played` as the round it led to.
func to_text(played: Round) -> String:
	var fields := {
		"level": level_id,
		"seed": seed_value,
		"lap": lap,
		"inputs": _input_runs(),
		"final": final_state(played),
	}
	return JSON.stringify(fields, "\t", false) + "\n"


## The recorded controls as runs of equal steps, such as "30 left, 1 left+launch, 12 none".
func _input_runs() -> String:
	var runs := PackedStringArray()
	var start := 0
	for index in _held.size():
		if index + 1 == _held.size() or _held[index + 1] != _held[index]:
			runs.append("%d %s" % [index + 1 - start, _controls_text(_held[index])])
			start = index + 1
	return ", ".join(runs)


static func _controls_text(held: int) -> String:
	var names := PackedStringArray()
	for control in _CONTROLS:
		if held & _CONTROLS[control]:
			names.append(control)
	return "none" if names.is_empty() else "+".join(names)
