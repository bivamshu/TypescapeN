extends Node2D
## Shown when the player hits a wall or runs out of time.

@onready var level_label = $LevelLabel
@onready var wpm_label = $WPMLabel

var level_path := "res://scenes/levels/level_1.tscn"
var player_wpm := 0


func _ready() -> void:
	level_label.text = "Level " + level_path.get_file().get_basename().trim_prefix("level_")
	wpm_label.text = "Words per minute: %d" % player_wpm
	$MainMenu.pressed.connect(_on_main_menu_button_pressed)


func set_level_data(path: String, wpm: int) -> void:
	level_path = path
	player_wpm = wpm


func _on_replay_button_pressed() -> void:
	get_tree().change_scene_to_file(level_path)


func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Home_Page.tscn")
