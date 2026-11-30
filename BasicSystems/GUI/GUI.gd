class_name GUI extends Node

@export var inventory: SwiftInventory:
	set(value):
		%SwiftGrid.swift_inventory = value
		inventory = value
	get:
		return %SwiftGrid.swift_inventory

func _ready() -> void:
	GuiMgr.gui = self
