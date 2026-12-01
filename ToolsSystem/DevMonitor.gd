extends Node

@export var interface: Control

func show(info: DevMonitorInfo):
	if not interface:
		return
	interface.visible = true
	interface.namelbl.text = info.name
	interface.hplbl.text = "HP: " + str(info.hp)
	interface.set_position(info.pos)

func empty() -> void:
	if interface:
		interface.visible = false
