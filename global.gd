extends Node2D

var player : Player
var block_manager : BlockManager
var chunk_manager : ChunkManager

var gravity : float = 9.8

@onready var fps : Label = get_node("Label")

func _process(delta: float) -> void:
	fps.text = str(Engine.get_frames_per_second())
