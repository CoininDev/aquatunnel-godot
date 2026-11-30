class_name ChunkLoadComp extends Node
@export var active_chunk_range: int = 40

# Dormigxitaj cxunkoj havas 
@export var sleeping_chunk_range: int = 1

## Node whose position drives chunk loading. Defaults to the parent.
@export var target: Node2D

var current_chunk: Vector2i = Vector2i(999,999)

func _ready() -> void:
	if target == null:
		target = get_parent() as Node2D
	if target == null:
		push_error("ChunkLoadComp needs a Node2D target (set `target` or parent it under a Node2D)")
		set_process(false)

func _process(delta: float) -> void:
	# Tempa sencimigajxo
	if Input.is_action_just_pressed("action"):
		World.create_chunk(World.local_to_chunk_coords(target.global_position) + Vector2i(1, 0))
	
	if detect_chunk_change():
		var range = calculate_range()
		World.sync_chunks(range)

func detect_chunk_change() -> bool:
	var player_pos = target.global_position
	var chunk = World.local_to_chunk_coords(player_pos)
	if chunk != current_chunk:
		current_chunk = chunk
		return true
	return false

# 1 = plene aktiva
# 0 = dormigxita
# nothing = malaktiva
func calculate_range() -> Dictionary[Vector2i, int]:
	var retorno: Dictionary[Vector2i, int] = {}
	for x in range(
		current_chunk.x + sleeping_chunk_range,
		current_chunk.x - sleeping_chunk_range +1
	):
		for y in range(
			current_chunk.y + sleeping_chunk_range,
			current_chunk.y - sleeping_chunk_range +1
		):
			retorno.set(Vector2i(x, y), 0)
	
	for x in range(
		current_chunk.x - active_chunk_range,
		current_chunk.x + active_chunk_range +1
	):
		for y in range(
			current_chunk.y - active_chunk_range,
			current_chunk.y + active_chunk_range +1
		):
			retorno.set(Vector2i(x, y), 1)
	return retorno
