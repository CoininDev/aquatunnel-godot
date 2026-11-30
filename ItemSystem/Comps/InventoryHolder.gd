class_name InventoryHolderComp extends Component

@export var inventory_size: int = 16
## Optional authored initial content; a detached snapshot is created at runtime.
@export var template: SwiftInventory

var inventory: SwiftInventory

func _ready() -> void:
	if template:
		inventory = template.create_snapshot()
		if inventory == null:
			push_error("Invalid inventory template: ", template.resource_path)
	if inventory == null:
		inventory = SwiftInventory.new()
		inventory.size = inventory_size
