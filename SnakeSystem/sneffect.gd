class_name SnakeComponent extends Node
var body: SnakeBody
func _ready() -> void:
	if get_parent() is SnakeBody:
		body = get_parent()
	else:
		push_error("SnakeComponent deve ser filho de SnakeBody")
		queue_free()


func apply_locomotion(_d: float) -> void:
	pass 
