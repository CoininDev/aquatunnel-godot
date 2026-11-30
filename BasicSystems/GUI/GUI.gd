class_name GUI extends Node

## Injected dependency: the HUD displays this holder's inventory and follows its changes.
@export var inventory_holder: InventoryHolderComp:
	set(value):
		if inventory_holder and inventory_holder.inventory_changed.is_connected(show_inventory):
			inventory_holder.inventory_changed.disconnect(show_inventory)
		inventory_holder = value
		if inventory_holder:
			inventory_holder.inventory_changed.connect(show_inventory)
		if is_node_ready():
			show_inventory(inventory_holder.inventory if inventory_holder else null)

func _ready() -> void:
	GuiMgr.gui = self
	if inventory_holder:
		show_inventory(inventory_holder.inventory)

func show_inventory(inv: SwiftInventory) -> void:
	%SwiftGrid.swift_inventory = inv
