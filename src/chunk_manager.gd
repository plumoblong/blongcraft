extends Node
class_name ChunkManager

var _chunk_to_position : Dictionary[Chunk, Vector2i]  = {}
var _position_to_chunk : Dictionary[Vector2i, Chunk]  = {}

var _chunks : Array = []

func _ready() -> void:
	
	for i in get_parent().get_children():
		if i is Chunk:
			_chunks.append(i)
			
	_G.chunk_manager = self
	print(_chunks)
			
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
	else:
		print("chunk is null!")
