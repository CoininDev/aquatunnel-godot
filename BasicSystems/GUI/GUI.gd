class_name GUI extends Node

## Unique name of the inventory view inside the GUI scene (fallback for `inventory_view`).
const INVENTORY_VIEW_NAME := "%SwiftGrid"
const GUI_MGR_PATH := ^"/root/GuiMgr"

## Optional, duck-typed: any Node exposing `signal inventory_changed(inventory)` and an
## `inventory` property. The HUD displays that inventory and follows its changes.
@export var inventory_holder: Node:
	set(value):
		if value and not _is_inventory_holder(value):
			push_warning("GUI: %s lacks `inventory_changed` signal or `inventory` property; ignoring it" % value.name)
			value = null
		if inventory_holder and inventory_holder.is_connected("inventory_changed", show_inventory):
			inventory_holder.disconnect("inventory_changed", show_inventory)
		inventory_holder = value
		if inventory_holder:
			inventory_holder.connect("inventory_changed", show_inventory)
		if is_node_ready():
			_refresh()

## Duck-typed view exposing a `swift_inventory` property. Defaults to `INVENTORY_VIEW_NAME`.
@export var inventory_view: Control

func _ready() -> void:
	var gui_mgr := get_node_or_null(GUI_MGR_PATH)
	if gui_mgr:
		gui_mgr.gui = self
	else:
		push_warning("GUI: GuiMgr autoload not found; GUI will not be globally reachable")
	if inventory_view == null:
		inventory_view = get_node_or_null(INVENTORY_VIEW_NAME) as Control
	if inventory_view == null or not "swift_inventory" in inventory_view:
		push_warning("GUI: no inventory view (`%s`) with `swift_inventory`; inventory will not be shown" % INVENTORY_VIEW_NAME)
		inventory_view = null
	# Without a holder, keep whatever inventory the view was authored with.
	if inventory_holder:
		_refresh()

func show_inventory(inv: Resource) -> void:
	if inventory_view:
		inventory_view.set("swift_inventory", inv)

func _refresh() -> void:
	show_inventory(inventory_holder.get("inventory") if inventory_holder else null)

static func _is_inventory_holder(node: Node) -> bool:
	return node.has_signal("inventory_changed") and "inventory" in node
