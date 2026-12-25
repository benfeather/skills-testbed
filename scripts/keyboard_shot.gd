extends RefCounted
## The setup of `bun run shot`: plays the scene through real key events, and logs an error, which
## fails the shot, unless the keys moved the paddle and launched the ball.


func setup(root: Node) -> void:
	var tree := root.get_tree()
	await _hold_key(tree, KEY_RIGHT, 20)
	await _hold_key(tree, KEY_SPACE, 2)
	await _hold_key(tree, KEY_LEFT, 40)
	var played: Round = root.get("_round")
	if played.phase != Round.Phase.IN_PLAY:
		push_error("the space key did not launch the ball")
	if played.paddle.get_center().x >= Field.SIZE.x >> 1:
		push_error("the arrow keys did not move the paddle")


func _hold_key(tree: SceneTree, key: Key, ticks: int) -> void:
	_send(key, true)
	for _tick in ticks:
		await tree.physics_frame
	_send(key, false)


func _send(key: Key, is_pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = is_pressed
	Input.parse_input_event(event)
