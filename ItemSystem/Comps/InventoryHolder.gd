class_name InventoryHolderComp extends Component

var inventory: SwiftInventory

func _ready() -> void:
	inventory = GuiMgr.gui.inventory
