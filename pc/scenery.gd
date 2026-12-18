extends RefCounted


# Only batch immovable decorations. Leave physics bodies, breakables, props,
# shaders and independently visible meshes under their original owners.
static func batch(park):
	var groups = {}
	for node in park.get_children():
		if not node is MeshInstance3D or node.material_override or not node.visible:
			continue
		if not node.mesh is BoxMesh and not node.mesh is QuadMesh:
			continue
		var mat = node.mesh.material
		if not mat is StandardMaterial3D or mat.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
			continue
		var cell = (node.position / 22.).floor()
		var id = [
			cell,
			mat.albedo_texture,
			node.cast_shadow,
			node.mesh.get_class(),
			node.visibility_range_end,
			mat.metallic
		]
		if not groups.has(id):
			groups[id] = []
		groups[id].append(node)
	for items in groups.values():
		if items.size() < 3:
			continue
		var first = items[0]
		var group = MultiMeshInstance3D.new()
		group.cast_shadow = first.cast_shadow
		group.visibility_range_end = first.visibility_range_end
		group.visibility_range_end_margin = first.visibility_range_end_margin
		var data = MultiMesh.new()
		data.transform_format = MultiMesh.TRANSFORM_3D
		data.use_colors = true
		data.mesh = first.mesh.duplicate()
		var mat = first.mesh.material.duplicate()
		mat.albedo_color = Color.WHITE
		mat.vertex_color_use_as_albedo = true
		data.mesh.material = mat
		data.instance_count = items.size()
		for i in items.size():
			var piece = items[i]
			data.set_instance_transform(i, piece.transform)
			data.set_instance_color(i, piece.mesh.material.albedo_color)
		group.multimesh = data
		park.add_child(group)
		for piece in items:
			piece.free()
