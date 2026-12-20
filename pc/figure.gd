extends Node3D
signal knocked_down(seconds)
var tumble = preload("res://tumble.gd").new()
var shirt = "e3d8b9"
var flesh = "c28a66"
var hat = "744637"
var hair = "3a291e"
var style = "Jimmy"
var rig = Skeleton3D.new()
var action = ""
var remaining = 0.0
var duration = 1.0
var phase = 0.0
var stride = 0.0
var crouch = 0.0
var carry = 0.0
var breath = 0.0
var landing = 0.0
var airborne = false
const JOINTS = [
	"hips",
	"chest",
	"head",
	"arm_r",
	"elbow_r",
	"leg_r",
	"knee_r",
	"arm_l",
	"elbow_l",
	"leg_l",
	"knee_l"
]
const PARENTS = [-1, 0, 1, 1, 3, 0, 5, 1, 7, 0, 9]
const ORIGINS = [
	Vector3(0, .926, 0),
	Vector3(0, 1.04, 0),
	Vector3(0, 1.535, 0),
	Vector3(-.18, 1.437, 0),
	Vector3(-.236, 1.201, 0),
	Vector3(-.116, .926, 0),
	Vector3(-.12, .48, -.016),
	Vector3(.18, 1.437, 0),
	Vector3(.236, 1.201, 0),
	Vector3(.116, .926, 0),
	Vector3(.12, .48, -.016)
]


func _ready():
	setup_motion()
	var body = MeshInstance3D.new()
	body.mesh = preload("res://resident_mesh.res")
	rig.add_child(body)
	body.skin = rig.create_skin_from_rest_transforms()
	for i in body.mesh.get_surface_count():
		var section = body.mesh.surface_get_name(i)
		if section == "hair":
			body.set_surface_override_material(i, Art.material(hair))
			continue
		var cloth = ShaderMaterial.new()
		cloth.shader = preload("res://wardrobe.gdshader")
		cloth.set_shader_parameter("flesh", Color(flesh))
		cloth.set_shader_parameter("cotton", Color(shirt))
		cloth.set_shader_parameter("fabric", Art.grain)
		cloth.set_shader_parameter("sleeve", section == "arm")
		cloth.set_shader_parameter("deputy", style == "Sheriff Ray")
		body.set_surface_override_material(i, cloth)
	var head = BoneAttachment3D.new()
	rig.add_child(head)
	head.bone_name = "head"
	for side in [-1, 1]:
		Art.piece(
			head, Vector3(side * .035, .125, -.127), Vector3(.029, .016, .024), "e2d9bf", "egg"
		)
		Art.piece(
			head, Vector3(side * .035, .125, -.139), Vector3(.011, .011, .006), "30231d", "egg"
		)
		Art.piece(head, Vector3(side * .035, .144, -.132), Vector3(.044, .008, .009), hair, "egg").rotation.z = (
			side * .15
		)
	if style in ["Darla", "June"]:
		Art.piece(head, Vector3(0, .096, .029), Vector3(.202, .26, .133), hair, "egg")
		Art.piece(head, Vector3(0, .036, .1), Vector3(.084, .23, .099), hair, "egg").rotation.x = -.5
	elif style == "Burt":
		Art.piece(head, Vector3(0, .069, -.135), Vector3(.091, .024, .019), hair, "egg")
	else:
		Art.piece(head, Vector3(0, .193, -.05), Vector3(.203, .126, .237), hat, "egg")
		Art.piece(head, Vector3(0, .165, -.15), Vector3(.212, .018, .156), hat, "egg")
		if style == "Sheriff Ray":
			Art.piece(head, Vector3(0, .165, -.05), Vector3(.34, .018, .36), hat, "tube")
		if style == "Jimmy":
			Art.piece(head, Vector3(0, .054, -.118), Vector3(.115, .073, .047), "573e30", "egg")
			Art.piece(head, Vector3(0, .072, -.143), Vector3(.062, .014, .012), "402822", "egg")
			for x in [-.019, -.009, .012, .022]:
				Art.piece(head, Vector3(x, .074, -.149), Vector3(.008, .007, .004), "cabf9b")
		if style == "Jimmy":
			Art.piece(head, Vector3(0, .252, -.044), Vector3(.023, .015, .023), "543127", "egg")
			Art.piece(head, Vector3(0, .174, .054), Vector3(.103, .032, .019), "453128", "egg")
			for i in 9:
				var a = (i - 4) * .35
				var lock = Art.piece(
					head,
					Vector3(.078 * sin(a), .073, .081 * cos(a)),
					Vector3(.041, .128 + .03 * sin(i * 4.), .036),
					"483326" if i % 2 else hair,
					"egg"
				)
				lock.rotation.z = sin(a) * .24
			Art.piece(head, Vector3(0, .082, .039), Vector3(.157, .134, .082), hair, "egg")


func play(clip, seconds):
	if clip == "fall":
		tumble.begin(self, global_basis.inverse() * get_parent().velocity)
		knocked_down.emit(seconds)
	action = clip
	remaining = seconds
	duration = seconds


func pose(index, x, y = 0.0, z = 0.0):
	rig.set_bone_pose_rotation(index, Quaternion.from_euler(Vector3(x, y, z)))


func animate(dt, speed, air = false, duck = false, holding = false):
	remaining = max(0, remaining - dt)
	var progress = 1 - remaining / duration
	var hit = sin(PI * progress) if remaining > 0 else 0
	if airborne and not air:
		landing = 1.0
	airborne = air
	landing = move_toward(landing, 0, dt * 5)
	breath += dt * 2.25
	stride = lerpf(stride, minf(speed / 5.0, 1.0), 1 - exp(-16 * dt))
	phase += dt * (4 + min(speed, 7) * 1.25)
	crouch = move_toward(crouch, 1 if duck else 0, dt * 6)
	carry = move_toward(carry, 1 if holding else 0, dt * 6)
	var bend = crouch * .91 + landing * .35
	var fall = action == "fall" and remaining > 0
	var lean = -.19 * stride - .41 * bend + sin(breath) * .015
	if action == "hit":
		lean += hit * .63
	if action == "pickup":
		lean -= hit * .95
	rig.set_bone_pose_position(
		0,
		(
			ORIGINS[0]
			+ Vector3(
				.018 * sin(phase) * stride,
				cos(phase * 2) * .027 * stride - .31 * crouch - .08 * landing,
				0
			)
		)
	)
	pose(0, 0, -.11 * sin(phase) * stride)
	pose(1, lean, .26 * sin(phase) * stride + (.48 * hit if action == "punch" else 0))
	pose(2, -lean * .65, -.15 * sin(phase) * stride + .11 * sin(breath * .4))
	for i in 2:
		var index = 3 + 4 * i
		var cycle = phase + i * PI
		var swing = sin(cycle) * stride
		var kick = hit if action == "kick" and i == 1 else 0
		var punch = hit if action == "punch" and i == 0 else 0
		var lift = hit if action in ["throw", "stretch"] else 0
		pose(index + 2, (.65 - i * .9 if air else bend + .76 * swing) + 1.54 * kick)
		pose(index + 3, -1.72 * bend - max(0, -cos(cycle)) * .91 * stride - .28 * float(air))
		pose(
			index,
			lerp(-swing * .68, 1.17, carry) + 1.55 * punch + 2.38 * lift,
			0,
			(2 * i - 1) * (.03 + .16 * float(air))
		)
		pose(index + 1, (.14 + .67 * stride + .32 * carry) * (1 - punch))

	if fall:
		tumble.solve(self, dt, smoothstep(0, .12, progress) * (1 - smoothstep(.63, 1, progress)))


func setup_motion():
	add_child(rig)
	for i in JOINTS.size():
		rig.add_bone(JOINTS[i])
		var parent = PARENTS[i]
		var origin = ORIGINS[i]
		if parent >= 0:
			rig.set_bone_parent(i, parent)
			origin -= ORIGINS[parent]
		rig.set_bone_rest(i, Transform3D(Basis.IDENTITY, origin))
	rig.reset_bone_poses()
