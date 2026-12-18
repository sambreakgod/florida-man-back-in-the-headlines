extends SceneTree


func _init():
	var mesh = ArrayMesh.new()
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://rig.json"))
	for key in data:
		var row = data[key]
		var arrays = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vectors(row[0])
		var uv = PackedVector2Array()
		for point in arrays[Mesh.ARRAY_VERTEX]:
			uv.append(Vector2(point.x, point.y))
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_NORMAL] = vectors(row[1])
		arrays[Mesh.ARRAY_BONES] = PackedInt32Array(row[2])
		arrays[Mesh.ARRAY_WEIGHTS] = PackedFloat32Array(row[3])
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(row[4])
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_name(mesh.get_surface_count() - 1, key)
	var result = ResourceSaver.save(mesh, "res://resident_mesh.res", ResourceSaver.FLAG_COMPRESS)
	quit(result)


func vectors(values):
	var output = PackedVector3Array()
	for i in range(0, values.size(), 3):
		output.append(Vector3(values[i], values[i + 1], values[i + 2]))
	return output
