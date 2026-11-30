extends CharacterBody2D

const MAX_SPEED = 300.0
const ACCELERATION = 500.0
const DRAG = 400.0

func _ready() -> void:
	var holder := $ComponentManager.require_component(InventoryHolderComp) as InventoryHolderComp
	GuiMgr.gui.show_inventory(holder.inventory)

func _physics_process(delta: float) -> void:
	move(delta)
	look()

func move(delta: float) -> void:
	var direction := Input.get_vector("left", "right", "up", "down")

	if direction != Vector2.ZERO:
		var target_velocity = direction * MAX_SPEED
		velocity = velocity.move_toward(target_velocity, ACCELERATION * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, DRAG * delta)

	move_and_slide()

func look() -> void:
	var mouse_position = get_global_mouse_position()
	look_at(mouse_position)
	#$Sprite2D.flip_v = not (-90 <= rotation_degrees and rotation_degrees <= 90)
