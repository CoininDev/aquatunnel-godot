class_name DevMonitorComp extends Node

## Fallback sibling name for `health_source`.
const HEALTH_SOURCE_NAME := "HealthComp"
## Fallback location of the DevMonitor service (autoload).
const DEV_MONITOR_PATH := ^"/root/DevMonitor"

## Required: node being monitored. Defaults to the parent.
@export var target: Node2D
## Optional, duck-typed: any Node exposing `hp`. Defaults to a sibling named `HEALTH_SOURCE_NAME`.
@export var health_source: Node
## Optional: service exposing `show(DevMonitorInfo)` and `empty()`. Defaults to the DevMonitor autoload.
@export var monitor: Node

var area: Area2D

func _ready() -> void:
	if target == null:
		target = get_parent() as Node2D
	if target == null:
		push_error("DevMonitorComp: needs a Node2D target (set `target` or parent it under a Node2D)")
		set_process(false)
		return
	if monitor == null:
		monitor = get_node_or_null(DEV_MONITOR_PATH)
	if monitor == null or not (monitor.has_method("show") and monitor.has_method("empty")):
		push_warning("DevMonitorComp: DevMonitor service not found at %s; monitoring disabled" % DEV_MONITOR_PATH)
		set_process(false)
		return
	if health_source == null:
		health_source = get_parent().get_node_or_null(HEALTH_SOURCE_NAME)
	if health_source and not "hp" in health_source:
		push_warning("DevMonitorComp: health_source %s has no `hp`; HP will not be shown" % health_source.name)
		health_source = null
	var shape = CircleShape2D.new()
	shape.radius = 10
	var col = CollisionShape2D.new()
	col.shape = shape
	area = Area2D.new()
	area.add_child(col)
	self.add_child(area)
	area.mouse_entered.connect(show)
	area.mouse_exited.connect(monitor.empty)

func _process(_delta: float) -> void:
	area.global_position = target.global_position

func show() -> void:
	var i = DevMonitorInfo.new()
	i.name = target.name
	if is_instance_valid(health_source):
		i.hp = health_source.get("hp")
	i.pos = target.global_position
	monitor.show(i)
