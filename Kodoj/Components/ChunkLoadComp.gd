class_name ChunkLoadComp
extends Component
@export var active_chunk_range: int = 40

# Dormigxitaj cxunkoj havas 
@export var sleeping_chunk_range: int = 1

var current_chunk: Vector2i = Vector2i(999,999)

func _process(delta: float) -> void:
	# Tempa sencimigajxo
	if Input.is_action_just_pressed("action"):
		World.create_chunk(World.local_to_chunk_coords(mgr.daddy.global_position) + Vector2i(1, 0))
	
	if detect_chunk_change():
		var range = calculate_range()
		update_chunks(range)

func detect_chunk_change() -> bool:
	var player_pos = mgr.daddy.global_position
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

func update_chunks(data: Dictionary[Vector2i, int]):
	# by now, sleeping and inactive chunks will be identical
	var spawned = World.get_children()
	var spawned_positions: Dictionary[Vector2i, bool] = {}
	
	for chunk in spawned:
		var chunk_pos = World.local_to_chunk_coords(chunk.global_position + Vector2(1, 1))
		spawned_positions[chunk_pos] = true
		if not data.has(chunk_pos):
			chunk.queue_free()

	for chunk_pos in data:
		if not spawned_positions.has(chunk_pos):
			World.create_chunk(chunk_pos)
