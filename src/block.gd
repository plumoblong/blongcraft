extends Resource
class_name Block

@export var id : int = 0
@export var name : String = "Air"

@export var texture : Texture2D
@export var texture_top : Texture2D
@export var texture_bottom : Texture2D
@export var texture_west : Texture2D
@export var texture_east : Texture2D
@export var texture_south : Texture2D
@export var texture_north : Texture2D


var textures : Array[Texture2D]:
	get:
		return [texture_top, texture, texture_bottom]
