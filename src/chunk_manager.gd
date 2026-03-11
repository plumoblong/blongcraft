extends Node
class_name ChunkManager

const CHUNK_SCENE : PackedScene = preload("res://prefab/chunk.tscn")

var render_distance : int = 3
var _chunk_to_position : Dictionary[Chunk, Vector2i]  = {}
var _position_to_chunk : Dictionary[Vector2i, Chunk]  = {}

var _chunks : Array[Chunk] = []

func _ready() -> void:
	_G.chunk_manager = self
	for i in range(render_distance * render_distance):
		var chunk : Chunk = CHUNK_SCENE.instantiate() as Chunk
		get_parent().add_child.call_deferred(chunk)
		_chunks.append(chunk)
	for x : int in range(render_distance):
		for y : int in range(render_distance):
			var index : int = (y * render_distance) + x;
			var half_rd : int = floori(float(render_distance) / 2.0)
			_chunks[index].set_chunk_position(Vector2i(x - half_rd, y - half_rd))
func update_chunk_position(chunk : Chunk, current_position : Vector2i, previous_position : Vector2i) -> void:
	var chunk_at_position : Chunk = _position_to_chunk.get(previous_position)
	if chunk_at_position != null and chunk_at_position == chunk:
		_position_to_chunk.erase(previous_position)
	_chunk_to_position[chunk] = current_position
	_position_to_chunk[current_position] = chunk

func set_block(global_position : Vector3i, block : Block) -> void:
	var chunk_tile_position : Vector2i = Vector2i(floori(global_position.x / float(Chunk.DIMENSIONS.x)), floori(global_position.z / float(Chunk.DIMENSIONS.z)))
	var chunk : Chunk = _position_to_chunk.get(chunk_tile_position)
	if chunk != null:
		chunk.set_block(global_position - Vector3i(chunk.global_position), block)

func _physics_process(_delta: float) -> void:
	_update_player_chunk()
	
func _update_player_chunk():
	var player_chunk_pos : Vector2i
	player_chunk_pos.x = floori(_G.player.global_position.x / float(Chunk.DIMENSIONS.x))
	player_chunk_pos.y = floori(_G.player.global_position.z / float(Chunk.DIMENSIONS.z))
		
	for chunk in _chunks:
		var chunk_position = _chunk_to_position[chunk]
			
		var new_chunk_x : int = int(posmod(chunk_position.x - player_chunk_pos.x + render_distance / 2, render_distance) + player_chunk_pos.x - render_distance / 2)
		var new_chunk_z : int = int(posmod(chunk_position.y - player_chunk_pos.y + render_distance / 2, render_distance) + player_chunk_pos.y - render_distance / 2)
			
		if new_chunk_x != chunk_position.x or new_chunk_z != chunk_position.y:
			if _position_to_chunk.has(chunk_position):
				_position_to_chunk.erase(chunk_position)
				
			var new_pos : Vector2i = Vector2i(new_chunk_x, new_chunk_z)
			
			_chunk_to_position[chunk] = new_pos
			_position_to_chunk[new_pos] = chunk
				
			chunk.set_chunk_position.call_deferred(new_pos)
