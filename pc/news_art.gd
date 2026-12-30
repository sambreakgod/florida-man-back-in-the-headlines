extends RefCounted
# Temporary set dressing, in metres. Everything belongs to the current attempt.
static func window(stage, point):
	var booth = StaticBody3D.new()
	stage.add_child(booth)
	booth.position = point
	# Serving opening is 2.4 m wide, 1.7 m tall. Colliders match the painted frame.
	for piece in [
		[Vector3(0, .42, 0), Vector3(.32, .84, 4), "a83f27"],
		[Vector3(0, 2.92, 0), Vector3(.32, .76, 4), "a83f27"],
		[Vector3(0, 1.69, -1.6), Vector3(.32, 1.70, .8), "f7cd72"],
		[Vector3(0, 1.69, 1.6), Vector3(.32, 1.70, .8), "f7cd72"]
	]:
		Art.box(booth, piece[0], piece[1])
		Art.piece(booth, piece[0], piece[1], piece[2])
	Art.piece(booth, Vector3(0, .82, 0), Vector3(.8, .08, 2.55), "777672")
	Art.piece(booth, Vector3(1.4, 1.64, 0), Vector3(.12, 3.26, 4), "263e3b")
	for side in [-1, 1]:
		Art.piece(booth, Vector3(.73, 1.64, side * 1.96), Vector3(1.48, 3.26, .1), "954327")
		Art.piece(booth, Vector3(-.178, 1.68, side * 1.23), Vector3(.055, 1.72, .07), "fdf2d0")
	for i in 12:
		Art.piece(booth, Vector3(.32, 3.32, (i - 5.5) * .36), Vector3(2.55, .14, .36),
			"f5e6bb" if i % 2 else "be4727")
	Art.sign(booth, Vector3(-.2, 2.92, 0), "SNAP SHACK   •   PICK UP", .0044).rotation.y = -PI / 2


static func rubber_toy(body):
	Art.piece(body, Vector3.ZERO, Vector3(.33, .27, .72), "5eb742", "egg")
	Art.piece(body, Vector3(0, .02, -.33), Vector3(.32, .17, .41), "9ad13a", "egg")
	Art.piece(body, Vector3(0, -.035, -.37), Vector3(.31, .036, .36), "f8ce61", "egg")
	Art.piece(body, Vector3(0, .035, .33), Vector3(.2, .15, .37), "3d8e47", "egg")
	for i in 5:
		Art.piece(body, Vector3(0, .135, i * .08 - .12), Vector3(.065, .09, .066), "297552", "cone")
	for side in [-1, 1]:
		for end in [-1, 1]:
			Art.piece(body, Vector3(side * .16, -.045, end * .175), Vector3(.16, .09, .12), "9ad13a", "egg")
		Art.piece(body, Vector3(side * .09, .128, -.22), Vector3(.113, .12, .123), "fff3bb", "egg")
		Art.piece(body, Vector3(side * .10, .147, -.27), Vector3(.046, .061, .045), "21332e", "egg")


static func ring(parent, point, radius):
	var mesh = TorusMesh.new()
	mesh.inner_radius = radius - .085
	mesh.outer_radius = radius
	mesh.material = Art.material("ffc540")
	var rim = MeshInstance3D.new()
	rim.mesh = mesh
	parent.add_child(rim)
	rim.position = point
	rim.scale.y = .32
	return rim


static func road(stage, gates, stop):
	for center in gates:
		for side in [-1, 1]:
			var base = center + Vector3.RIGHT * side * 2.5
			Art.piece(stage, base + Vector3.UP * .57, Vector3(.25, 1.14, .25), "e75020", "tube")
			Art.piece(stage, base + Vector3.UP * .82, Vector3(.268, .26, .268), "f5e6bb", "tube")
		Art.piece(stage, center + Vector3.UP * .10, Vector3(5, .012, .21), "ffc540")
	for side in [-1, 1]:
		Art.piece(stage, stop + Vector3(2.68 * side, .10, 0), Vector3(.17, .015, 9.), "ffc540")
		Art.piece(stage, stop + Vector3(0, .10, 4.5 * side), Vector3(5.5, .015, .17), "ffc540")
	var sign = Art.sign(stage, stop + Vector3(0, 1.85, 5.2), "SHERIFF   /   PULL OVER", .0065)
	sign.rotation.y = PI


static func soda(mower):
	var case = Art.joint(mower, Vector3(.0, .81, .94))
	Art.piece(case, Vector3.ZERO, Vector3(.73, .25, .34), "c35427")
	Art.sign(case, Vector3(0, 0, .18), "GATOR POP", .00185)
	for i in 6:
		Art.piece(case, Vector3((i - 2.5) * .111, .14, 0), Vector3(.094, .10, .094), "ded5b6", "tube")
	return case


static func flood(parent):
	var water = ShaderMaterial.new()
	water.shader = preload("res://creek_water.gdshader")
	water.set_shader_parameter("waves", Art.grain)
	Art.piece(parent, Vector3(27, .088, 3.), Vector3(8.3, .06, 17.), "507778").material_override = water
	for i in 6:
		Art.piece(parent, Vector3(27, .12, -4. + 2.7 * i), Vector3(.12, .014, 1.3), "bdad70")
	for side in [-1, 1]:
		for z in [-4., 3., 10.]:
			var base = Vector3(27. + side * 3.75, .11, z)
			Art.piece(parent, base + Vector3.UP * .36, Vector3(.5, .72, .5), "e76024", "cone")
			Art.piece(parent, base + Vector3.UP * .28, Vector3(.35, .13, .35), "f8e9c2", "tube")
	Art.sign(parent, Vector3(27., 1.1, 11.), "ROAD CLOSED    /    FISH CROSSING", .005).rotation.y = PI
