extends Node
var materials = {}
var meshes = {}
var grain = NoiseTexture2D.new()


func _ready():
	grain.noise = FastNoiseLite.new()
	grain.noise.frequency = 0.045
	grain.color_ramp = Gradient.new()
	grain.color_ramp.colors = PackedColorArray([Color("a6a299"), Color("fffefa")])
	grain.seamless = true
	grain.generate_mipmaps = true


func material(tint):
	if not materials.has(tint):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(tint).lightened(0.012)
		mat.roughness = 0.88
		if tint in ["475860", "30434a", "343d42"]:
			mat.metallic = 0.6
			mat.roughness = 0.29
		if tint in ["ac6039", "713e2b", "777672"]:
			mat.metallic = 0.42
		mat.albedo_texture = grain
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.31, 0.18, 0.31)
		materials[tint] = mat
	return materials[tint]


func joint(parent, p):
	var node = Node3D.new()
	parent.add_child(node)
	node.position = p
	return node


func piece(parent, p, size, tint, kind = "box"):
	var key = kind + tint
	if not meshes.has(key):
		var mesh
		match kind:
			"egg":
				mesh = SphereMesh.new()
				mesh.radial_segments = 12
				mesh.rings = 7
			"tube", "cone":
				mesh = CylinderMesh.new()
				mesh.height = 1
				mesh.radial_segments = 12
				if kind == "cone":
					mesh.top_radius = 0.08
			_:
				mesh = BoxMesh.new()
		mesh.material = material(tint)
		meshes[key] = mesh
	var part = MeshInstance3D.new()
	part.mesh = meshes[key]
	parent.add_child(part)
	part.position = p
	part.scale = size
	if size.length() < 0.85 and not parent is CharacterBody3D:
		part.visibility_range_end = 32
		part.visibility_range_end_margin = 3
		if parent == get_tree().current_scene or size.length() < 0.23:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part


func box(body, p, size):
	var col = CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	col.shape.size = size
	body.add_child(col)
	col.position = p
	return col


func capsule(body):
	var col = CollisionShape3D.new()
	col.shape = CapsuleShape3D.new()
	col.shape.radius = 0.34
	col.shape.height = 1.8
	body.add_child(col)
	col.position.y = 0.9
	return col


class SilentSign:
	extends Node3D
	var text = ""
	var billboard = 0


func sign(parent, p, words, width = 0.012):
	if DisplayServer.get_name() == "headless":
		var placeholder = SilentSign.new()
		parent.add_child(placeholder)
		return placeholder
	var label = Label3D.new()
	label.layers = 2
	label.text = words if words else "▼"
	label.double_sided = false
	label.pixel_size = width
	label.font_size = 52
	label.outline_size = 6
	label.modulate = Color("fff1bc")
	label.visibility_range_end = 52
	parent.add_child(label)
	label.position = p
	return label
