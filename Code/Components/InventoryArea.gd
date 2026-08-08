class_name InventoryArea extends Area2D

@export var comp: InventoryComp

func _process(_celta: float) -> void:
	if Input.is_action_just_pressed("collect"):
		for i in self.get_overlapping_areas():
			if i.is_in_group("ItemBag"):
				var inv = i.get_node("ComponentManager/InventoryComp") as InventoryComp
				var slot = inv.inventory[0]
				comp.add_item_first_slot(slot)
				i.queue_free()
