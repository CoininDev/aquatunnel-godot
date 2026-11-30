class_name DevMonitorInterface
extends PanelContainer

const DEV_MONITOR_PATH := ^"/root/DevMonitor"

var namelbl: Label
var hplbl: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var margin = MarginContainer.new()
	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	add_child(margin)
	
	namelbl = Label.new()
	namelbl.name = "NameLbl"
	vbox.add_child(namelbl)
	hplbl = Label.new()
	hplbl.name = "HpLbl"
	vbox.add_child(hplbl)
	
	var monitor := get_node_or_null(DEV_MONITOR_PATH)
	if monitor:
		monitor.interface = self
	else:
		push_warning("DevMonitorInterface: DevMonitor autoload not found at %s" % DEV_MONITOR_PATH)
