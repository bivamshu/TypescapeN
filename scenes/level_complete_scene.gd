extends Node2D
## Shown at the end of a level.

const LAST_LEVEL := 2

var level := 1
var player_wpm := 0


func _ready() -> void:
	$Level.text = "Level %d" % level
	$WPMLabel.text = "Words per minute: %d" % player_wpm
	$NextLevelButton.visible = level < LAST_LEVEL
	$NextLevelButton.pressed.connect(_open_level.bind(level + 1))
	$MainMenuButton.pressed.connect(_on_menu_pressed)


func set_level_data(path: String, wpm: int) -> void:
	level = path.get_file().get_basename().trim_prefix("level_").to_int()
	player_wpm = wpm


func _open_level(number: int) -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_%d.tscn" % number)


func _on_replay_pressed() -> void:
	_open_level(level)


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Home_Page.tscn")
