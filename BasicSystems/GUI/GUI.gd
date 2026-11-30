class_name GUI extends Node

func _ready() -> void:
	GuiMgr.gui = self

func show_inventory(inv: SwiftInventory) -> void:
	%SwiftGrid.swift_inventory = inv
