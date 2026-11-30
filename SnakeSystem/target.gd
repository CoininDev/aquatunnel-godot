#target
extends Node2D

@export var follow_mouse: bool = true

func _process(_d: float) -> void:
	if Input.is_action_just_pressed("action"):
		follow_mouse = not follow_mouse
	
	if follow_mouse:
		global_position = get_global_mouse_position()
