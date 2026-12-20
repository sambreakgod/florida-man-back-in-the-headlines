extends RefCounted
var rng = RandomNumberGenerator.new()
var cards = {}
var crown
var breeze = []
var flag = PlaneMesh.new()


func _init():
	rng.seed = 13497
	for id in ["oak", "cypress", "tuft", "palm"]:
		var mat = StandardMaterial3D.new()
		mat.albedo_texture = load("res://media/" + id + ".res")
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = .39
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness = .95
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mat.backlight_enabled = true
		mat.backlight = Color(.31, .34, .19)
		if id in ["oak", "cypress"]:
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
			mat.billboard_keep_scale = true
			mat.albedo_color = Color("afb8be")
		var quad = QuadMesh.new()
		if id in ["tuft", "palm"]:
			var flexible = ShaderMaterial.new()
			flexible.shader = preload("res://fronds.gdshader")
			flexible.set_shader_parameter("palm", id == "palm")
			flexible.set_shader_parameter("leaves", mat.albedo_texture)
			breeze.append(flexible)
			quad.material = flexible
		else:
			quad.material = mat
		cards[id] = quad
	crown = build_crown()
	flag.orientation = PlaneMesh.FACE_Z
	flag.size = Vector2(1.32, .70)
	flag.subdivide_width = 32
	flag.subdivide_depth = 10
	flag.material = ShaderMaterial.new()
	flag.material.shader = preload("res://pennant.gdshader")
	breeze.append(flag.material)


func wind(clock, wetness):
	for material in breeze:
		material.set_shader_parameter("wind", Vector2(clock, wetness))


func place(parent, mesh, p, size, shadow = false):
	var node = MeshInstance3D.new()
	parent.add_child(node)
	node.mesh = mesh
	node.position = p
	node.scale = size
	if not shadow:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


func border(park):
	for edge in 4:
		for i in 24:
			var d = rng.randf_range(2, 12)
			var u = i * 5.3 - 60 + rng.randf_range(-1, 1)
			var p = (
				Vector3(u, 0, 7 + (45 + d) * (1 if edge == 0 else -1))
				if edge < 2
				else Vector3((54 + d) * (1 if edge == 2 else -1), 0, u + 7)
			)
			var h = rng.randf_range(8, 18)
			var oak = rng.randf() > .45
			place(
				park,
				cards.oak if oak else cards.cypress,
				p + Vector3.UP * (h * .5 - 1),
				Vector3(h * (1.25 if oak else .76), h, 1)
			)
			var hedge = p
			if edge < 2:
				hedge.z = 7 + 44 * (1 if edge == 0 else -1)
			else:
				hedge.x = 53 * (1 if edge == 2 else -1)
			place(park, cards.oak, hedge, Vector3(10, 7, 1))


func tuft(parent, p):
	var h = rng.randf_range(.32, .81)
	for j in 2:
		var node = place(parent, cards.tuft, p + Vector3.UP * (h * .46), Vector3(h * 1.3, h, 1))
		node.rotation.y = j * PI * .5 + .27
		node.visibility_range_end = 29
		node.visibility_range_end_margin = 2


func build_crown():
	# A shared mesh of arching, folded fronds. The texture runs from stem to tip.
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(cards.palm.material)
	for leaf in 19:
		var rot = Basis(Vector3.UP, leaf * 2.39996)
		var length = rng.randf_range(2.65, 3.9)
		var lift = lerpf(2.6, -1.75, leaf / 18.)
		for i in 9:
			var t = i / 8.
			for j in [-1, 0, 1]:
				st.set_uv(Vector2(t, j * .5 + .5))
				st.add_vertex(
					rot * Vector3(t * length, t * lift + sin(t * PI) * .91 - .36 * abs(j), j * .79)
				)
		for i in 8:
			for j in 2:
				var start = leaf * 27 + i * 3 + j
				for v in [0, 1, 3, 1, 4, 3]:
					st.add_index(start + v)
	st.generate_normals()
	return st.commit()


func palm(trunk, h):
	var node = place(
		trunk, crown, Vector3.UP * h * .5, Vector3.ONE * rng.randf_range(.81, 1.12), true
	)
	node.rotation.y = rng.randf_range(0, TAU)
	trunk.get_child(1).hide()
	Art.piece(trunk, Vector3.ZERO, Vector3(.37, h, .37), "73503a", "tube")
	Art.piece(trunk, Vector3.UP * (h * .5 - .36), Vector3(.74, 1.3, .74), "654737", "egg")
