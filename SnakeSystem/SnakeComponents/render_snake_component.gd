class_name RenderLine2DSnakeComponent extends SnakeComponent

@export var line2d: Line2D
func _process(_d: float) -> void:
	line2d.points = body.positions
