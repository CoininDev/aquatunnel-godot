extends Area2D

func _ready() -> void:
	var item = $ComponentManager/InventoryComp.inventory[0].item as Item
	if item != null:
		$Sprite2D.texture = item.sprite
