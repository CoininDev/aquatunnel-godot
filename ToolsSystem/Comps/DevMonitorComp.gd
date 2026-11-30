class_name DevMonitorComp extends Node

## Node being monitored. Defaults to the parent.
@export var target: Node2D
## Optional sibling exposing `hp` (duck-typed). Defaults to a sibling named "HealthComp".
@export var health_comp: Node

var area: Area2D

func _ready() -> void:
	if target == null:
		target = get_parent() as Node2D
	if target == null:
		push_error("DevMonitorComp needs a Node2D target (set `target` or parent it under a Node2D)")
		set_process(false)
		return
	if health_comp == null:
		health_comp = get_parent().get_node_or_null("HealthComp")
	var shape = CircleShape2D.new()
	shape.radius = 10
	var col = CollisionShape2D.new()
	col.shape = shape
	area = Area2D.new()
	area.add_child(col)
	self.add_child(area)
	area.mouse_entered.connect(show)
	area.mouse_exited.connect(DevMonitor.empty)

func _process(_delta: float) -> void:
	area.global_position = target.global_position

func show() -> void:
	var i = DevMonitorInfo.new()
	i.name = target.name
	if health_comp and "hp" in health_comp:
		i.hp = health_comp.hp
	i.pos = target.global_position
	DevMonitor.show(i)
