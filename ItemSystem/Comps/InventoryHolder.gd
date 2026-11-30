class_name InventoryHolderComp extends Component

signal inventory_changed(inventory: SwiftInventory)

@export var inventory_size: int = 16
## Optional authored initial content; a detached snapshot is created at runtime.
@export var template: SwiftInventory

var inventory: SwiftInventory:
	set(value):
		if inventory == value: return
		inventory = value
		inventory_changed.emit(inventory)

func _ready() -> void:
	var inv: SwiftInventory
	if template:
		inv = template.create_snapshot()
		if inv == null:
			push_error("Invalid inventory template: ", template.resource_path)
	if inv == null:
		inv = SwiftInventory.new()
		inv.size = inventory_size
	inventory = inv
