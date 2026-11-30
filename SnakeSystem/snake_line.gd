class_name SnakeBody extends Node2D

@export_subgroup("configuration")
@export var segment_count: int = 50
@export var segment_length: float = 10.0
@export var head_speed: float = 200.0
@export var head_turn_speed: float = 6.0 # rad/s
@export var lateral_friction: float = 0.3
@export var damping: float = 0.9 # energy loss (0.9 = a lot, 0.99 = a little)
@export var constraint_iterations: int = 15 
@export var max_bend_angle: float = 0.9  
@export var bend_stiffness: float = 0.6  
@export var desired_distance: float = 8.0


@export_subgroup("nodes")
@export var target: Node2D
@export var head_controlled: bool = true

# --- Verlet Physics ---
var positions: PackedVector2Array = []
var previous_positions: PackedVector2Array = []
var head_direction: Vector2 = Vector2.LEFT

var inv_mass: PackedFloat32Array = []
var pending_forces: Array[Dictionary] = []

func _ready() -> void:
	positions.resize(segment_count)
	previous_positions.resize(segment_count)
	inv_mass.resize(segment_count)
	
	var start_pos = Vector2.ZERO
	for i in range(segment_count):
		var pos = start_pos + Vector2(segment_length * i, 0)
		positions[i] = pos
		previous_positions[i] = pos


func apply_force_at(point_index: int, force: Vector2) -> void:
	if point_index < 0 or point_index >= segment_count: return
	pending_forces.append({"index": point_index, "force": force})

func harpoon_pull(point_index: int, pull_target: Vector2, strength: float) -> void:
	if point_index < 0 or point_index >= segment_count: return
	var direction = (pull_target - positions[point_index]).normalized()
	apply_force_at(point_index, direction * strength)

func _physics_process(delta: float) -> void:
	if not target and head_controlled: return

	_apply_pending_forces(delta)
	_integrate_verlet(delta)
	
	if head_controlled and target:
		_control_head(delta)
	
	_solve_distance_constraints()
	_solve_angular_constraints()

func _apply_pending_forces(delta: float) -> void:
	for force_data in pending_forces:
		var idx = force_data["index"]
		var force = force_data["force"]
		var displacement = force * delta * delta
		previous_positions[idx] -= displacement
	pending_forces.clear()

func _integrate_verlet(_d: float) -> void:
	for i in range(segment_count):
		if head_controlled and i == 0: continue
		
		var current = positions[i]
		var previous = previous_positions[i]
		var velocity = (current - previous) * damping
		
		# Atrito direcional: desliza fácil para frente, difícil para os lados
		var dir = (current - previous).normalized() if current != previous else Vector2.ZERO
		var forward_vel = dir * velocity.dot(dir)
		var lateral_vel = velocity - forward_vel
		
		# Lateral perde mais energia (simula escamas empurrando no chão)
		velocity = forward_vel + lateral_vel * lateral_friction # 0.3 a 0.6
		
		previous_positions[i] = current
		positions[i] = current + velocity

func _control_head(delta: float) -> void:
	if not target: return
	
	var to_target = target.global_position - positions[0]
	var distance = to_target.length()
	
	if distance < desired_distance: return
	
	var desired_direction = to_target / distance
	
	head_direction = head_direction.lerp(desired_direction, head_turn_speed * delta).normalized()
	
	var move_distance = min(head_speed * delta, distance)
	var new_pos = positions[0] + head_direction * move_distance
	
	previous_positions[0] = positions[0]
	positions[0] = new_pos

func _solve_distance_constraints() -> void:
	for _iter in range(constraint_iterations):
		for i in range(1, segment_count):
			var p1 = positions[i - 1]
			var p2 = positions[i]
			var delta_vec = p2 - p1
			var current_dist = delta_vec.length()
			
			if current_dist < 0.001: continue
			
			var diff = (current_dist - segment_length) / current_dist
			var offset = delta_vec * diff * 0.5
			
			if head_controlled and i == 1:
				positions[i] -= offset * 2.0
			elif head_controlled and i - 1 == 0:
				positions[i] += offset * 2.0
			else:
				positions[i - 1] += offset
				positions[i] -= offset

func _solve_angular_constraints() -> void:
	var limit := deg_to_rad(max_bend_angle)
	for i in range(1, segment_count - 1):
		var v1 := positions[i] - positions[i - 1]
		var v2 := positions[i + 1] - positions[i]
		if v1.length_squared() < 0.0001 or v2.length_squared() < 0.0001:
			continue
		
		var deviation := v1.angle_to(v2)
		var excess := absf(deviation) - limit
		if excess <= 0.0:
			continue
		
		var correction: float = -signf(deviation) * excess * bend_stiffness
		var w_sum := inv_mass[i] + inv_mass[i + 1]
		if w_sum <= 0.0: continue
		
		var share_next := inv_mass[i + 1] / w_sum
		positions[i + 1] = positions[i] + v2.rotated(correction * share_next)
		positions[i] -= v2.rotated(correction * share_next) * (1.0 - share_next) * 0.5
