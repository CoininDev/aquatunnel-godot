class_name RenderLine2DSnakeComponent extends SnakeComponent

## Required: Line2D that renders the body. Defaults to the parent.
@export var line2d: Line2D

func _ready() -> void:
	super()
	if line2d == null:
		line2d = get_parent() as Line2D
	if line2d == null:
		push_error("RenderLine2DSnakeComponent: needs a Line2D (set `line2d` or parent it under a Line2D)")
		set_process(false)

func _process(_d: float) -> void:
	if body:
		line2d.points = body.positions
