@tool
extends Node
class_name BlockManager

@export var chunk_material : StandardMaterial3D

@export var air : Block
@export var stone : Block
@export var dirt : Block
@export var grass : Block

var _atlas_lut : Dictionary[Texture2D, Vector2i] = {}
const TEXTURE_SIZE : Vector2i = Vector2i(16, 16)

var _grid_width : int = 4
var _grid_height : int

var texture_atlas_size : Vector2

func _ready() -> void:
	var block_textures : Array[Texture2D] = _get_distinct_textures([air, stone, dirt, grass])
	for i : int in range(block_textures.size()):
		var texture : Texture2D = block_textures[i]
		_atlas_lut[texture] = Vector2i(i % _grid_width, floori(float(i) / float(_grid_width)))
	_grid_height = ceili(float(block_textures.size()) / float(_grid_width))
	
	var image : Image = Image.create(_grid_width * TEXTURE_SIZE.x, _grid_height * TEXTURE_SIZE.y, false, Image.FORMAT_RGBA8)
	
	for x : int in range(_grid_width):
		for y : int in range(_grid_height):
			var image_index : int = x + y * _grid_width
			
			if image_index >= block_textures.size(): continue
			
			var current_image : Image = block_textures[image_index].get_image()
			current_image.convert(Image.FORMAT_RGBA8)
			
			image.blit_rect(current_image, Rect2i(Vector2i.ZERO, TEXTURE_SIZE), Vector2i(x, y) * TEXTURE_SIZE)
			
	var texture_atlas : ImageTexture = ImageTexture.create_from_image(image)
	
	chunk_material = StandardMaterial3D.new()
	chunk_material.albedo_texture = texture_atlas
	chunk_material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	chunk_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	chunk_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	
	texture_atlas_size = Vector2(_grid_width,  _grid_height)
	
	if get_parent() == null: return
	get_parent().block_manager = self
	
func _get_distinct_textures(blocks: Array[Block]) -> Array[Texture2D]:
	var seen: Array[Texture2D] = []
	for block: Block in blocks:
		for texture: Texture2D in block.textures:
			if texture != null and texture not in seen:
				seen.append(texture)
	return seen
	
func get_texture_atlas_position(texture : Texture2D) -> Vector2i:
	if texture == null:
		return Vector2i.ZERO
	else:
		return _atlas_lut[texture]
