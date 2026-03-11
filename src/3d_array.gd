class_name Array3D

var data_x: Dictionary  # key: int (x), value: PackedByteArray (y*z)
var data_y: Dictionary  # key: int (y), value: PackedByteArray (x*z)
var data_z: Dictionary  # key: int (z), value: PackedByteArray (x*y)

var size_x: int
var size_y: int
var size_z: int
var _stride_y: int  # = size_x
var _stride_z: int  # = size_x * size_y


func _init(x: int, y: int, z: int, default_value: int = 0) -> void:
	size_x    = x
	size_y    = y
	size_z    = z
	_stride_y = x
	_stride_z = x * y

	for i in x:
		var slice := PackedByteArray()
		slice.resize(y * z)
		if default_value != 0: slice.fill(default_value)
		data_x[i] = slice

	for i in y:
		var slice := PackedByteArray()
		slice.resize(x * z)
		if default_value != 0: slice.fill(default_value)
		data_y[i] = slice

	for i in z:
		var slice := PackedByteArray()
		slice.resize(x * y)
		if default_value != 0: slice.fill(default_value)
		data_z[i] = slice


func get_value(x: int, y: int, z: int) -> int:
	assert(x >= 0 and x < size_x and y >= 0 and y < size_y and z >= 0 and z < size_z,
		"Array3D: (%d,%d,%d) out of bounds (%d,%d,%d)" % [x, y, z, size_x, size_y, size_z])
	return data_z[z][y * _stride_y + x]


func set_value(x: int, y: int, z: int, value: int) -> void:
	assert(x >= 0 and x < size_x and y >= 0 and y < size_y and z >= 0 and z < size_z,
		"Array3D: (%d,%d,%d) out of bounds (%d,%d,%d)" % [x, y, z, size_x, size_y, size_z])
	data_x[x][z * size_y + y] = value
	data_y[y][x * size_z + z] = value
	data_z[z][y * _stride_y + x] = value


func get_slice_x(x: int) -> PackedByteArray: return data_x[x]
func get_slice_y(y: int) -> PackedByteArray: return data_y[y]
func get_slice_z(z: int) -> PackedByteArray: return data_z[z]


func fill(value: int) -> void:
	for slice in data_x.values(): slice.fill(value)
	for slice in data_y.values(): slice.fill(value)
	for slice in data_z.values(): slice.fill(value)


func fill_region(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int, value: int) -> void:
	for z in range(z0, z1):
		var slice: PackedByteArray = data_z[z]
		for y in range(y0, y1):
			var row_start := y * _stride_y + x0
			for x in range(x1 - x0):
				slice[row_start + x] = value


func copy_from(other: Array3D) -> void:
	for k in other.data_x: data_x[k] = other.data_x[k].duplicate()
	for k in other.data_y: data_y[k] = other.data_y[k].duplicate()
	for k in other.data_z: data_z[k] = other.data_z[k].duplicate()


func in_bounds(x: int, y: int, z: int) -> bool:
	return x >= 0 and x < size_x \
	   and y >= 0 and y < size_y \
	   and z >= 0 and z < size_z


func size() -> Vector3i:
	return Vector3i(size_x, size_y, size_z)
