extends SceneTree
## A robot plays a level by typing, and checks that it can be finished and lost, and that every button leads somewhere.
## godot --headless --fixed-fps 60 --path . -s tests/play.gd -- 1

var level := 1
var ticks := 0
var stage := "win"
var player: Node
var jumps := 0


func _initialize() -> void:
	level = int(OS.get_cmdline_user_args()[0])
	_open()


func _open() -> void:
	player = null
	change_scene_to_file("res://scenes/levels/level_%d.tscn" % level)


func _type(word: String) -> void:
	for letter in word:
		var key := InputEventKey.new()
		key.unicode = letter.unicode_at(0)
		key.pressed = true
		root.push_input(key)


func _end(ok: bool, what: String) -> void:
	print("PASS " if ok else "FAIL ", "level %d: %s" % [level, what])
	quit(0 if ok else 1)


func _physics_process(_delta: float) -> bool:
	ticks += 1
	var scene := current_scene
	if scene == null or ticks > 60 * 400:
		if ticks > 60 * 400:
			_end(false, "took too long, at x %d" % (player.position.x if is_instance_valid(player) else 0.0))
		return false
	match [stage, scene.name]:
		["win", _] when scene.has_node("player"):
			player = scene.get_node("player")
			if not player.playing or player.finished:
				return false
			if player.is_on_floor() and player.running and player.test_move(player.global_transform.translated(Vector2(0, -3)), Vector2(24, 0)):
				_type(player.jump_label.text)
				jumps += 1
			elif player.time_left < 4.0 or not player.running:
				_type(player.run_label.text)
		["win", "Game Over"]:
			_end(false, "the robot lost")
		["win", _] when scene.has_node("NextLevelButton"):
			print("finished in %d s, %d jumps, %s, next level button %s" % [ticks / 60, jumps, scene.get_node("WPMLabel").text, scene.get_node("NextLevelButton").visible])
			stage = "lose"
			scene.get_node("ReplayButton").pressed.emit()
		["lose", _] when scene.has_node("player"):
			player = scene.get_node("player")
			if player.playing and not player.running:
				_type(player.run_label.text)
		["lose", "Game Over"]:
			stage = "menu"
			scene.get_node("MainMenu").pressed.emit()
		["menu", _] when scene.has_node("VBoxContainer/Start"):
			_end(root.get_child_count() == 1, "won, replayed, lost and went back to the menu")
	return false
