extends Node

# Cxunksistemo
# 1 Abstraktigo
@export var gen_seed: int = 0
@export var tile_size: int = 16 #en pikselo
@export var tiles_per_chunk: int = 16 # 16x16

func local_to_tile_coords(local_pos: Vector2) -> Vector2i:
	return Vector2i(
		floori(local_pos.x / tile_size),
		floori(local_pos.y / tile_size)
	)

func tile_to_local_coords(tile_pos: Vector2i) -> Vector2:
	return Vector2(tile_pos * tile_size)

func local_to_chunk_coords(local_pos: Vector2) -> Vector2i:
	var tile = local_to_tile_coords(local_pos)
	return Vector2i(
		floori(float(tile.x) / tiles_per_chunk),
		floori(float(tile.y) / tiles_per_chunk)
	)

func chunk_to_local_coords(chunk_pos: Vector2i) -> Vector2:
	return Vector2(chunk_pos * tiles_per_chunk * tile_size)

# --- IMPLEMENTADO DE LA GENERADO ---

func gen_chunk_matrix(chunk_pos: Vector2i) -> Dictionary[Vector2i, int]:
	var matrix: Dictionary[Vector2i, int] = {}
	if chunk_pos.y < 0:
		for x in range(tiles_per_chunk):
			for y in range(tiles_per_chunk):
				var local_tile_pos = Vector2i(x, y)
				matrix[local_tile_pos] = 1
		return matrix
	# 1. Agordi la bruogeneratoron (Noise)
	var noise = FastNoiseLite.new()
	noise.seed = gen_seed
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.03 # Gxustigu laux bezono (pli malgranda = pli grandaj terenoj)
	
	# 2. Kalkuli la globalan komencpozicion de cxi tiu cxunko (en kaheloj)
	var chunk_offset_x = chunk_pos.x * tiles_per_chunk
	var chunk_offset_y = chunk_pos.y * tiles_per_chunk
	
	# 3. Iteracii tra cxiu kahelo en la chunko
	for x in range(tiles_per_chunk):
		for y in range(tiles_per_chunk):
			# Ni uzas globalajn koordinatojn por la bruo, por ke chunkoj perfekte konektigxu
			var global_x = chunk_offset_x + x
			var global_y = chunk_offset_y + y
			
			var noise_value = noise.get_noise_2d(global_x, global_y)
			
			# 4. Difini kahelajn ID-ojn (Tile IDs) bazitajn sur la bruo
			var tile_id = 0 # 0 = Aero (Malplena)
			var threshold = 0.005
			if noise_value > threshold:
				tile_id = 0 # 1 = Sxtono
			elif noise_value < threshold:
				tile_id = 1 # 0 = Akvo
			
			# Konservi en la vortaro kun LOKAJ koordinatoj (0 al 15)
			var local_tile_pos = Vector2i(x, y)
			matrix[local_tile_pos] = tile_id
			
	return matrix

# 2 Aplikigo
# Spawned chunks indexed by chunk position; internal, use the public API below.
var _chunks: Dictionary[Vector2i, Node] = {}

## Spawns the chunk at `chunk_pos` (no-op if already spawned).
func create_chunk(chunk_pos: Vector2i) -> void:
	if is_chunk_spawned(chunk_pos):
		return
	# 1. Krei la TileMapLayer
	var tml = TileMapLayer.new()
	tml.tile_set = preload("res://WorldSystem/Res/WorldTileSet.tres")
	tml.position = chunk_to_local_coords(chunk_pos)
	# 4. Populigi la cxungon
	var chunk_data = gen_chunk_matrix(chunk_pos)
	for x in range(tiles_per_chunk):
		for y in range(tiles_per_chunk):
			var inchunk_coords = Vector2i(x, y)
			tml.set_cell(inchunk_coords, 0, Vector2i(0, chunk_data[inchunk_coords]))
	# 5. Apliki
	_chunks[chunk_pos] = tml
	add_child(tml)

## Frees the chunk at `chunk_pos` (no-op if not spawned).
func free_chunk(chunk_pos: Vector2i) -> void:
	var chunk: Node = _chunks.get(chunk_pos)
	_chunks.erase(chunk_pos)
	if is_instance_valid(chunk):
		chunk.queue_free()

func is_chunk_spawned(chunk_pos: Vector2i) -> bool:
	return is_instance_valid(_chunks.get(chunk_pos))

func get_spawned_chunk_positions() -> Array[Vector2i]:
	return _chunks.keys()

## Spawns chunks present in `data` and frees spawned chunks absent from it.
## By now, sleeping and inactive chunks are treated identically.
func sync_chunks(data: Dictionary[Vector2i, int]) -> void:
	for chunk_pos in _chunks.keys():
		if not data.has(chunk_pos):
			free_chunk(chunk_pos)
	for chunk_pos in data:
		create_chunk(chunk_pos)

# 3 Postaplikigo
# Gxi estas rezervita por postcxunklokigaj agoj, ekzemple mobspauxnado aux ilspauxnado
