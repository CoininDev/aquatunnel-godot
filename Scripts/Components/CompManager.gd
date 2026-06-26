class_name ComponentManager
extends Node

@export var daddy: Node = self.get_parent()

func _enter_tree() -> void:
	for child in get_children():
		child.mgr = self

func require_component(type: GDScript) -> Component:
	for child in get_children():
		if child.get_script() == type:
			return child
	push_error("Couldn't find component: ", type)
	return null
