@tool
extends Resource
class_name Block

@export var texture : Texture2D
@export var texture_top : Texture2D
@export var texture_bottom : Texture2D

var textures : Array[Texture2D]:
	get:
		return [texture_top, texture, texture_bottom]
