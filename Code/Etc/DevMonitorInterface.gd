class_name DevMonitorInterface
extends PanelContainer

var namelbl: Label
var hplbl: Label

func _ready() -> void:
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
	
	DevMonitor.interface = self
