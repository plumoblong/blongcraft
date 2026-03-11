extends CharacterBody3D
class_name Player

@onready var head : Node3D = get_node("Head")
@onready var camera : Camera3D = get_node("Head/Camera")
@onready var raycast : RayCast3D = get_node("Head/Camera/Raycast")
@onready var block_highlight : MeshInstance3D = get_node("BlockHighlight")

var _mouse_sensitivity : float = 0.005
var _movement_speed : float = 5.0
var _jump_velocity : float = 4.5

func _ready() -> void:
	_G.player = self
	global_position = Vector3(0.0, Chunk.DIMENSIONS.y + 1, 0.0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.screen_relative.x * _mouse_sensitivity)
		head.rotate_x(-event.screen_relative.y * _mouse_sensitivity)
		head.rotation_degrees.x = clampf(head.rotation_degrees.x, -90.0, 90.0)

func _process(_delta: float) -> void:
	_update_block_setting()
	
func _update_block_setting() -> void:
	if raycast.is_colliding() and raycast.get_collider() is Chunk:
		var chunk : Chunk = raycast.get_collider()
		block_highlight.visible = true
		var block_position : Vector3 = raycast.get_collision_point() - 0.5 * raycast.get_collision_normal()
		
		var int_block_position : Vector3 = Vector3(floori(block_position.x), floori(block_position.y), floori(block_position.z))
		
		block_highlight.global_position = int_block_position + (Vector3.ONE * 0.5)
		if Input.is_action_just_pressed("attack"):
			_G.chunk_manager.set_block(Vector3i(int_block_position), _G.block_manager.blocks[0])
		if Input.is_action_just_pressed("use"):
			_G.chunk_manager.set_block(Vector3i(int_block_position + raycast.get_collision_normal()), _G.block_manager.blocks[1])
	else:
		block_highlight.visible = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _G.gravity * delta

	if Input.is_action_pressed("jump") and is_on_floor():
		velocity.y = _jump_velocity

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * _movement_speed
		velocity.z = direction.z * _movement_speed
	else:
		velocity.x = move_toward(velocity.x, 0, _movement_speed)
		velocity.z = move_toward(velocity.z, 0, _movement_speed)
	
	if global_position.y < -16:
		global_position.y = Chunk.DIMENSIONS.y + 1.0
	
	move_and_slide()
