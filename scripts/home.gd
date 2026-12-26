extends Sprite2D
## The animated background of the menus, and what their buttons do.


func _ready() -> void:
	$AnimatedSprite2D.play()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_level_one_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")


func _on_level_two_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_2.tscn")
