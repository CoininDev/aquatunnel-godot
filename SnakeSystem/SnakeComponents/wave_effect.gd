class_name WaveSnakeComp extends SnakeComponent

@export var wave_amplitude: float = 150.0   
@export var wave_frequency: float = 0.6     
@export var wave_speed: float = 8.0         
@export var head_straight_segments: int = 7 
@export var tail_influence: float = 1.0     
@export var propulsion_force: float = 300.0

var time: float
func _physics_process(delta: float) -> void:
	if not body: return
	
	time += delta
	
	for i in range(head_straight_segments, body.segment_count):
		# Direção perpendicular ao segmento
		var dir = (body.positions[i] - body.positions[i - 1]).normalized()
		var perp = Vector2(-dir.y, dir.x)
		
		# Onda que se propaga pelo corpo
		var wave = sin(time * wave_speed - i * wave_frequency)
		
		# Fade-in depois da cabeça
		var head_falloff = clamp(float(i - head_straight_segments) / 3.0, 0.0, 1.0)
		
		# Aplica força lateral (ondulação)
		var lateral_force = perp * wave * wave_amplitude * head_falloff
		body.apply_force_at(i, lateral_force)
		
		# Propulsão para frente (derivada da ondulação real)
		# A cobra "empurra" a água/chão para trás, então vai para frente
		var forward_force = -dir * propulsion_force * abs(wave) 
		body.apply_force_at(i, forward_force)
