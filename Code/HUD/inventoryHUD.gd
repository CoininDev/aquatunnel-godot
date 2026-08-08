extends Control

@export var slot_hud_scene: PackedScene
@export var inventory: InventoryComp

@onready var grid = %GridContainer

func _ready() -> void:
	inventory.inventory_changed.connect(_on_inventory_changed)
	inventory.emit_changed()

func _on_inventory_changed(
	inv_state: Array[ItemSlot],
	hand_slot: ItemSlot
) -> void:
	if grid.get_child_count() != inv_state.size():
		for i in grid.get_children():
			i.queue_free()
		for i in inv_state.size():
			grid.add_child(slot_hud_scene.instantiate())

	for i in grid.get_child_count():
		var c = grid.get_child(i)
		if inv_state[i].item != null:
			c.get_node("Texture").texture = inv_state[i].item.sprite
			c.get_node("Label").visible = true
			c.get_node("Label").text = str(inv_state[i].quantity)
		else: 
			c.get_node("Label").visible = false
