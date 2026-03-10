class_name Array3D

var data: Array
var size_x: int
var size_y: int
var size_z: int


func _init(x: int, y: int, z: int, default_value = null) -> void:
	size_x = x
	size_y = y
	size_z = z
	data = []
	data.resize(x * y * z)
	data.fill(default_value)


func _index(x: int, y: int, z: int) -> int:
	return x + size_x * (y + size_y * z)


func get_value(x: int, y: int, z: int):
	assert(_in_bounds(x, y, z), "Array3D: index (%d, %d, %d) out of bounds (%d, %d, %d)" % [x, y, z, size_x, size_y, size_z])
	return data[_index(x, y, z)]


func set_value(x: int, y: int, z: int, value) -> void:
	assert(_in_bounds(x, y, z), "Array3D: index (%d, %d, %d) out of bounds (%d, %d, %d)" % [x, y, z, size_x, size_y, size_z])
	data[_index(x, y, z)] = value


func in_bounds(x: int, y: int, z: int) -> bool:
	return _in_bounds(x, y, z)


func fill(value) -> void:
	data.fill(value)


func size() -> Vector3i:
	return Vector3i(size_x, size_y, size_z)


func _in_bounds(x: int, y: int, z: int) -> bool:
	return x >= 0 and x < size_x \
	   and y >= 0 and y < size_y \
	   and z >= 0 and z < size_z
