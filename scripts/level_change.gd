extends Area2D
## The end of a level.


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("complete_level"):
		body.complete_level()
