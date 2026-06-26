class_name DevMonitorComp
extends Component

var area: Area2D
var health_comp: HealthComp
func _ready() -> void:
	var shape = CircleShape2D.new()
	shape.radius = 10
	var col = CollisionShape2D.new()
	col.shape = shape
	area = Area2D.new()
	area.add_child(col)
	self.add_child(area)
	area.mouse_entered.connect(show)
	area.mouse_exited.connect(DevMonitor.empty)
	health_comp = mgr.require_component(HealthComp)

func _process(delta: float) -> void:
	area.global_position = mgr.daddy.global_position

func show() -> void:
	print("enter")
	var i = DevMonitorInfo.new()
	i.name = mgr.daddy.name
	if health_comp:
		i.hp = health_comp.hp
	i.pos = mgr.daddy.global_position
	DevMonitor.show(i)
