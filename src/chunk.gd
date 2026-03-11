extends StaticBody3D
class_name Chunk

@export var hitbox : CollisionShape3D
@export var mesh_instance : MeshInstance3D

@export var noise : FastNoiseLite

const DIMENSIONS : Vector3i = Vector3i(8, 32, 8)

var chunk_position : Vector2i = Vector2i.ZERO

const _VERTICES : PackedVector3Array = [
	Vector3(0, 0, 0), Vector3(1, 0, 0),
	Vector3(0, 1, 0), Vector3(1, 1, 0),
	Vector3(0, 0, 1), Vector3(1, 0, 1),
	Vector3(0, 1, 1), Vector3(1, 1, 1)
]

const _FACE_TOP    : Array[int] = [2, 3, 7, 6]
const _FACE_BOTTOM : Array[int] = [0, 4, 5, 1]
const _FACE_LEFT   : Array[int] = [6, 4, 0, 2]
const _FACE_RIGHT  : Array[int] = [3, 1, 5, 7]
const _FACE_BACK   : Array[int] = [7, 5, 4, 6]
const _FACE_FRONT  : Array[int] = [2, 0, 1, 3]

var _surface_tool : SurfaceTool = SurfaceTool.new()

var _blocks : Array3D = Array3D.new(DIMENSIONS.x, DIMENSIONS.y, DIMENSIONS.z)
var _dirty_blocks: Array[Vector3i] = []

func set_chunk_position(pos : Vector2i) -> void:
	_G.chunk_manager.update_chunk_position(self, pos, chunk_position)
	chunk_position = pos
	global_position = Vector3(chunk_position.x * DIMENSIONS.x, 0.0, chunk_position.y * DIMENSIONS.z)
	generate()
	update()

func _ready() -> void:
	set_chunk_position(Vector2i(floori(global_position.x / float(DIMENSIONS.x)), floori(global_position.z / float(DIMENSIONS.z))))
	
func generate() -> void:
	if _G.block_manager == null: return
	if noise == null: return
	for x : int in range(DIMENSIONS.x):
		for y : int in range(DIMENSIONS.y):
			for z : int  in range(DIMENSIONS.z):
				
				var block : Block
				var global_block_position = chunk_position * Vector2i(DIMENSIONS.x, DIMENSIONS.z) + Vector2i(x, z)
				
				var ground_height : int = int(DIMENSIONS.y * (noise.get_noise_2d(global_block_position.x, global_block_position.y) + 1.0) / 2.0)
				
				if y < ground_height / 2:
					block = _G.block_manager.blocks[1]
				elif y < ground_height:
					block = _G.block_manager.blocks[2]
				elif y == ground_height:
					block = _G.block_manager.blocks[3]
				else:
					block = _G.block_manager.blocks[0]

				_blocks.set_value(x, y, z, block.id)
	print("Generated")
	
func update() -> void:
	if _G.block_manager == null: return
	_surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for x in range(DIMENSIONS.x):
		for y in range(DIMENSIONS.y):
			for z in range(DIMENSIONS.z):
				_create_block_mesh(Vector3i(x, y, z))
				
	
	_surface_tool.set_material(_G.block_manager.chunk_material)
	
	var mesh : ArrayMesh = _surface_tool.commit()
	mesh_instance.mesh = mesh
	hitbox.shape = mesh.create_trimesh_shape()
	
	print("Mesh Updated")
	
func _create_block_mesh(block_position : Vector3i) -> void:
	
	var block : Block = _G.block_manager.blocks[_blocks.get_value(block_position.x,  block_position.y, block_position.z)]
	
	if block == _G.block_manager.blocks[0]: return
	
	if _check_transparent(block_position + Vector3i.UP):
		_create_face_mesh(_FACE_TOP, block_position, block.texture if block.texture_top == null else block.texture_top)
		
	if _check_transparent(block_position + Vector3i.DOWN):
		_create_face_mesh(_FACE_BOTTOM, block_position, block.texture if block.texture_bottom != null else block.texture_bottom)
		
	if _check_transparent(block_position + Vector3i.LEFT):
		_create_face_mesh(_FACE_LEFT, block_position, block.texture)
		
	if _check_transparent(block_position + Vector3i.RIGHT):
		_create_face_mesh(_FACE_RIGHT, block_position, block.texture)

	if _check_transparent(block_position + Vector3i.FORWARD):
		_create_face_mesh(_FACE_FRONT, block_position, block.texture)
		
	if _check_transparent(block_position + Vector3i.BACK):
		_create_face_mesh(_FACE_BACK, block_position, block.texture)
	
func _create_face_mesh(face : Array[int], block_position : Vector3i, texture : Texture2D) -> void:
	
	var texture_position : Vector2i = _G.block_manager.get_texture_atlas_position(texture)
	
	var uv_offset : Vector2 = Vector2(texture_position) / _G.block_manager.texture_atlas_size
	var uv_width : float = 1.0 / _G.block_manager.texture_atlas_size.x
	var uv_height : float = 1.0 / _G.block_manager.texture_atlas_size.y
	
	#TOP LEFT
	#TOP RIGHT
	#BOTTOM RIGHT
	#BOTTOM LEFT
	
	var uvA : Vector2 = uv_offset + Vector2(0.0, 0.0)
	var uvB : Vector2 = uv_offset + Vector2(0.0, uv_height)
	var uvC : Vector2 = uv_offset + Vector2(uv_width, uv_height)
	var uvD : Vector2 = uv_offset + Vector2(uv_width, 0.0)
	
	var a : Vector3i = Vector3i(_VERTICES[face[0]]) + block_position
	var b : Vector3i = Vector3i(_VERTICES[face[1]]) + block_position
	var c : Vector3i = Vector3i(_VERTICES[face[2]]) + block_position
	var d : Vector3i = Vector3i(_VERTICES[face[3]]) + block_position
	
	var uv_triangle1 : PackedVector2Array = PackedVector2Array([uvA, uvB, uvC])
	var uv_triangle2 : PackedVector2Array = PackedVector2Array([uvA, uvC, uvD])
	
	var triangle1 : PackedVector3Array = PackedVector3Array([a, b, c])
	var triangle2 : PackedVector3Array = PackedVector3Array([a, c, d])
	
	var normal = (Vector3(c - a).cross(Vector3(b - a))).normalized()
	var normals = PackedVector3Array([normal, normal, normal])
	
	_surface_tool.add_triangle_fan(triangle1, uv_triangle1, PackedColorArray(), PackedVector2Array(), normals)
	_surface_tool.add_triangle_fan(triangle2, uv_triangle2, PackedColorArray(), PackedVector2Array(), normals)
	
func _check_transparent(block_position : Vector3i) -> bool:
	if block_position.x < 0 or block_position.x >= DIMENSIONS.x: return true
	if block_position.y < 0 or block_position.y >= DIMENSIONS.y: return true
	if block_position.z < 0 or block_position.z >= DIMENSIONS.z: return true
	
	return _blocks.get_value(block_position.x, block_position.y, block_position.z) == 0
	#TODO: add a parameter for transparent textures for the Block resource

func set_block(block_position : Vector3i, block : Block) -> void:
	_blocks.set_value(block_position.x, block_position.y, block_position.z, block.id)
	_dirty_blocks.append(block_position)
	# Also mark neighbours as dirty since their exposed faces may change
	_dirty_blocks.append(block_position + Vector3i.UP)
	_dirty_blocks.append(block_position + Vector3i.DOWN)
	_dirty_blocks.append(block_position + Vector3i.LEFT)
	_dirty_blocks.append(block_position + Vector3i.RIGHT)
	_dirty_blocks.append(block_position + Vector3i.FORWARD)
	_dirty_blocks.append(block_position + Vector3i.BACK)
	update()
