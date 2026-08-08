class_name InventoryComp extends Component

signal inventory_changed(inv_state: Array[ItemSlot], hand_slot: ItemSlot)

@export var slots: int = 8
@export var auto_load = true
@export var inventory: Array[ItemSlot]

# when the player is dragging a slot from one place to another
var hand_slot: ItemSlot

func emit_changed() -> void:
	print(inventory)
	inventory_changed.emit(inventory, hand_slot)

func valid_index(idx: int) -> bool:
	return idx >= 0 and idx < inventory.size()

func is_empty(slot: ItemSlot) -> bool:
	return slot == null or slot.item == null or slot.quantity <= 0

func can_stack(a: ItemSlot, b: ItemSlot) -> bool:
	if is_empty(a) or is_empty(b):
		return false
	return a.item.id == b.item.id


func _ready() -> void:
	if auto_load:
		inventory.resize(slots)
		for i in slots:
			inventory[i] = ItemSlot.new()

func add_item(slot: ItemSlot, idx: int) -> bool:
	if not valid_index(idx):
		printerr("Inventory: Invalid index")
		return false
	
	if is_empty(inventory[idx]):
		inventory[idx] = slot
		emit_changed()
		return true
	if can_stack(inventory[idx], slot):
		inventory[idx].quantity += slot.quantity
		emit_changed()
		return true
	printerr("Inventory: Couldn't add new item")
	return false

func add_item_first_slot(slot: ItemSlot) -> bool:
	for i in slots:
		if can_stack(inventory[i], slot):
			inventory[i].quantity += slot.quantity
			emit_changed()
			return true

	for i in slots:
		if is_empty(inventory[i]):
			inventory[i] = slot
			emit_changed()
			return true

	printerr("Inventory: couldn't add new item")
	return false

func drag_hand_slot(idx: int) -> bool:
	if valid_index(idx):
		var h = hand_slot
		hand_slot = inventory[idx]
		inventory[idx] = h
		emit_changed()
		return true
	return false

func drop_hand_slot(idx: int) -> bool:
	if valid_index(idx) and add_item(hand_slot, idx):
		hand_slot = ItemSlot.new()
		return true
	return false
