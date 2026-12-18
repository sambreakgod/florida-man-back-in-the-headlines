extends Node3D
# Survey locations are in park coordinates. Animals face local -Z.
const BLIND = Vector3(-13, 0, 36.4)
const NAMES = {"gator": "American alligator", "heron": "Great blue heron", "turtle": "Pond slider"}
const TIPS = {
	"gator": "Patrols the open channel ahead.",
	"heron": "Watch the shallows to the right.",
	"turtle": "Look for a sunlit log to the left."
}
var animals = {}
var tail = []
var jaw
var neck
var turtle_head
var age = 0.0
var rings = []


func _ready():
	shore()
	alligator()
	heron()
	turtle()
	update_poses()


func part(parent, p, size, color, shape = "egg"):
	return Art.piece(parent, p, size, color, shape)


func shore():
	var random = RandomNumberGenerator.new()
	random.seed = 947
	# Boardwalk runs flush with the walking surface.
	for n in 16:
		part(
			self,
			Vector3(-13, .066, 33 + n * .31),
			Vector3(3, .105, .294),
			"886243" if n % 3 else "73563c",
			"box"
		)
	for side in [-1, 1]:
		for n in 3:
			part(
				self,
				Vector3(-13 + side * 1.46, .41, 33 + n * 2.18),
				Vector3(.17, .87, .17),
				"654737",
				"tube"
			)
		part(
			self, Vector3(-13 + side * 1.46, .72, 35.14), Vector3(.095, .09, 4.55), "86674d", "box"
		)
	for i in 130:
		var p = Vector3(random.randf_range(-20, -7), 0, random.randf_range(45.3, 48))
		if i < 40:
			p = Vector3(
				-13 + (-1 if i % 2 else 1) * random.randf_range(2.8, 6),
				0,
				random.randf_range(35, 37)
			)
		var h = random.randf_range(.6, 1.54)
		part(self, p + Vector3.UP * h / 2, Vector3(.034, h, .034), "74753f", "tube")
		part(self, p + Vector3.UP * h, Vector3(.08, .31, .08), "754429", "tube")
		part(self, p + Vector3.UP * h * .3, Vector3(.13, h * .84, .07), "546235", "cone").rotation.z = (
			random.randf_range(-.64, .64)
		)
	for i in 4:
		var ring = MeshInstance3D.new()
		var mesh = TorusMesh.new()
		mesh.inner_radius = .93
		mesh.outer_radius = 1
		mesh.rings = 24
		mesh.ring_segments = 4
		mesh.material = Art.material("879f85")
		ring.mesh = mesh
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)
		rings.append(ring)


func alligator():
	var body = Art.joint(self, Vector3.ZERO)
	animals.gator = body
	part(body, Vector3.ZERO, Vector3(.73, .54, 1.98), "38452d")
	var hide = "485336"
	for j in 9:
		for k in [-1, 0, 1]:
			part(
				body,
				Vector3(.14 * k, .23 - .0018 * (j - 4) * (j - 4), .18 * j - .65),
				Vector3(.12, .105, .155),
				"2c381f",
				"cone"
			)
	var joint = body
	for i in 8:
		joint = Art.joint(joint, Vector3(0, 0, .69 if i == 0 else .19))
		tail.append(joint)
		part(joint, Vector3(0, 0, .11), Vector3(.46 - i * .052, .37 - i * .041, .46), hide)
		part(joint, Vector3(0, .19 - i * .021, .1), Vector3(.09, .14, .14), "303c29", "cone")
	var head = Art.joint(body, Vector3(0, .02, -.83))
	part(head, Vector3(0, .015, -.18), Vector3(.61, .39, .78), hide)
	part(head, Vector3(0, .02, -.61), Vector3(.45, .185, 1.04), "525c40")
	jaw = Art.joint(head, Vector3(0, -.064, -.18))
	part(jaw, Vector3(0, -.05, -.415), Vector3(.44, .135, 1.04), "a49a67")
	for s in [-1, 1]:
		for z in [-.47, .55]:
			part(body, Vector3(.36 * s, -.1, z), Vector3(.38, .17, .23), hide)
			part(body, Vector3(.52 * s, -.16, z + .13), Vector3(.17, .16, .46), hide)
		part(head, Vector3(.19 * s, .159, -.34), Vector3(.165, .16, .205), hide)
		part(head, Vector3(.22 * s, .174, -.396), Vector3(.092, .084, .083), "d1a53c")
		part(head, Vector3(.244 * s, .18, -.425), Vector3(.018, .061, .025), "161816")
		part(head, Vector3(.079 * s, .082, -1.01), Vector3(.055, .044, .08), "222a1e")
		for i in 10:
			var z = -.38 - i * .069
			var width = .207 * sqrt(1 - pow((z + .61) / .52, 2))
			part(head, Vector3(width * s, -.058, z), Vector3(.027, .083, .033), "e2daa9", "cone").rotation.x = PI


func heron():
	var bird = Art.joint(self, Vector3(-17.45, .81, 41.25))
	animals.heron = bird
	bird.rotation.y = -1.1
	for s in [-1, 1]:
		part(bird, Vector3(.077 * s, -.41, 0), Vector3(.029, .85, .029), "7b7248", "tube")
		part(bird, Vector3(.145 * s, .03, .055), Vector3(.13, .316, .65), "475663").rotation.x = -.24
	part(bird, Vector3.ZERO, Vector3(.35, .42, .73), "728693")
	neck = Art.joint(bird, Vector3(0, .06, -.21))
	part(neck, Vector3(0, .22, 0), Vector3(.129, .59, .16), "c9c5b3").rotation.x = .38
	part(neck, Vector3(0, .54, .026), Vector3(.115, .42, .12), "c7c9bc").rotation.x = -.41
	part(neck, Vector3(0, .73, -.071), Vector3(.16, .157, .31), "e4dfcb")
	part(neck, Vector3(0, .733, -.34), Vector3(.086, .39, .076), "da9d44", "cone").rotation.x = (
		-PI / 2
	)
	for s in [-1, 1]:
		part(neck, Vector3(.067 * s, .76, -.015), Vector3(.04, .052, .32), "243340")
		part(neck, Vector3(.078 * s, .749, -.137), Vector3(.035, .041, .043), "e1ad36")


func turtle():
	var slider = Art.joint(self, Vector3(-8.61, .36, 40.5))
	animals.turtle = slider
	part(self, slider.position - Vector3.UP * .23, Vector3(.47, 2.86, .47), "564033", "tube").rotation.z = 1.44
	slider.rotation.y = .84
	part(slider, Vector3.ZERO, Vector3(.55, .36, .72), "49512e")
	for j in 3:
		for i in [-1, 0, 1]:
			part(
				slider,
				Vector3(.148 * i, .156 - abs(i) * .034, (j - 1) * .186),
				Vector3(.154, .066, .19),
				"69703c"
			)
	for s in [-1, 1]:
		for z in [-.18, .17]:
			part(slider, Vector3(.25 * s, -.045, z), Vector3(.21, .09, .12), "555e33")
	turtle_head = Art.joint(slider, Vector3(0, .03, -.27))
	part(turtle_head, Vector3(0, .056, -.108), Vector3(.161, .17, .338), "657441")
	for s in [-1, 1]:
		part(turtle_head, Vector3(.062 * s, .075, -.14), Vector3(.041, .04, .091), "bf542e")
		part(turtle_head, Vector3(.05 * s, .097, -.204), Vector3(.043, .041, .05), "171b0d")


func _physics_process(dt):
	age += dt
	update_poses()


func update_poses():
	var t = age * .39
	var g = animals.gator
	g.position = Vector3(-13 + sin(t) * 2.35, .165 + .038 * sin(age * 2), 42.8 + .87 * cos(t))
	g.rotation.y = atan2(-2.35 * cos(t), .87 * sin(t))
	for i in tail.size():
		tail[i].rotation.y = .17 * sin(age * 3 - i * .66) - .08 * sin(t)
	jaw.rotation.x = -.32 * pow(maxf(0, sin(age * 1.36)), 6)
	neck.rotation.x = -.86 * pow(maxf(0, sin(age * .96)), 5) + .065 * sin(age * 3)
	turtle_head.rotation.x = .12 + .32 * sin(age * 1.73)
	for i in rings.size():
		var ring = rings[i]
		var fraction = fmod(age * .46 + i * .25, 1)
		ring.position = g.position + g.basis.z * (.19 + fraction * 1.2)
		ring.position.y = .081
		ring.scale = Vector3(.44 + fraction, .029 * (1.02 - fraction), .55 + fraction)
