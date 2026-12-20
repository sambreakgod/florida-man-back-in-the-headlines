extends RefCounted


# Only batch immovable decorations. Leave physics bodies, breakables, props,
# shaders and independently visible meshes under their original owners.
static func batch(park, tuft_mesh = null):
	var groups = {}
	for node in park.get_children():
		if not node is MeshInstance3D or node.material_override or not node.visible:
			continue
		# Market modules use the shared low-detail sphere and cylinder meshes.
		var round_stock = (
			tuft_mesh == null and (node.mesh is SphereMesh or node.mesh is CylinderMesh)
		)
		if not node.mesh is BoxMesh and not node.mesh is QuadMesh and not round_stock:
			continue
		var mat = node.mesh.material
		# Tufts share the wind material and keep per-instance transforms.
		var tuft = node.mesh == tuft_mesh
		if (
			not tuft
			and (
				not mat is StandardMaterial3D
				or mat.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED
			)
		):
			continue
		var cell = (node.position / 22.).floor()
		var id = [
			cell,
			mat if tuft else mat.albedo_texture,
			node.cast_shadow,
			node.mesh.get_class(),
			node.mesh.top_radius if node.mesh is CylinderMesh else 0.,
			node.visibility_range_end,
			0. if tuft else mat.metallic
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
		var tuft = first.mesh == tuft_mesh
		data.use_colors = not tuft
		if tuft:
			data.mesh = first.mesh
		else:
			data.mesh = first.mesh.duplicate()
			var mat = first.mesh.material.duplicate()
			mat.albedo_color = Color.WHITE
			mat.vertex_color_use_as_albedo = true
			data.mesh.material = mat
		data.instance_count = items.size()
		for i in items.size():
			var piece = items[i]
			data.set_instance_transform(i, piece.transform)
			if not tuft:
				data.set_instance_color(i, piece.mesh.material.albedo_color)
		group.multimesh = data
		park.add_child(group)
		for piece in items:
			piece.free()
