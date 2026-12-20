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
var gait = preload("res://gait.gd").new()
var performance
var footfall = false
var grip = 0.0
var burden = 0.0
var one_hand = false
var dodge_side = 0.0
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
	performance = preload("res://resident_motion.gd").new()
	performance.bind(self)
	breath = performance.time
	var body = MeshInstance3D.new()
	body.mesh = preload("res://resident_mesh.res")
	body.name = "Body"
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
		cloth.set_shader_parameter("deputy", get_parent().deputy)
		cloth.set_shader_parameter("stubble", style in ["Moe", "Burt", "Skip", "Sheriff Ray"])
		body.set_surface_override_material(i, cloth)
	var head = BoneAttachment3D.new()
	rig.add_child(head)
	head.bone_name = "head"
	performance.face(self, head)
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


func play(clip, seconds):
	if clip == "fall":
		tumble.begin(self, global_basis.inverse() * get_parent().velocity)
		knocked_down.emit(seconds)
	action = clip
	remaining = seconds
	duration = seconds


func pose(index, x, y = 0.0, z = 0.0):
	rig.set_bone_pose_rotation(index, Quaternion.from_euler(Vector3(x, y, z)))


func blend_pose(index, weight, x, y = 0.0, z = 0.0):
	var current = rig.get_bone_pose_rotation(index)
	rig.set_bone_pose_rotation(
		index, current.slerp(Quaternion.from_euler(Vector3(x, y, z)), weight)
	)


func animate(dt, speed, air = false, duck = false, holding = false):
	remaining = max(0, remaining - dt)
	var progress = 1 - remaining / duration
	if airborne and not air:
		landing = 1.0
	airborne = air
	landing = move_toward(landing, 0, dt * 5)
	breath += dt * 2.25
	stride = lerpf(stride, minf(speed / 5.0, 1.0), 1 - exp(-16 * dt))
	crouch = move_toward(crouch, 1 if duck else 0, dt * 6)
	carry = move_toward(carry, 1 if holding else 0, dt * 6)
	gait.advance(dt, speed, air, crouch, landing)
	footfall = gait.contact
	var lean = (
		-.23 * stride - .41 * crouch - .21 * landing + sin(breath) * .019 + .11 * burden * carry
	)
	var shift = -.028 * gait.sway + .008 * sin(breath * .53)
	rig.set_bone_pose_position(0, ORIGINS[0] + Vector3(shift, -gait.hip_drop, 0))
	pose(0, 0, -.09 * gait.swing, -.036 * gait.sway)
	pose(1, lean, .215 * gait.swing, .057 * gait.sway)
	pose(2, -lean * .69, -.125 * gait.swing + .084 * sin(breath * .46), -.027 * gait.sway)
	for i in 2:
		var arm = 3 + 4 * i
		var side = i * 2 - 1
		var leg = gait.leg(i)
		pose(arm + 2, leg.x)
		pose(arm + 3, leg.y)
		pose(11 + i, leg.z)
		var pump = side * gait.swing
		pose(arm, pump * (.31 + .42 * stride) - .16 * stride, 0, side * (.068 + .19 * gait.flight))
		pose(arm + 1, .13 + .95 * stride + .11 * maxf(0, pump))
		if one_hand and i == 1:
			continue
		blend_pose(arm, carry, .99 + .08 * stride + .07 * burden, 0, -side * .08)
		blend_pose(arm + 1, carry, .38 + .16 * burden)
	grip = carry * .6
	if performance:
		performance.animate(self, dt)
	if remaining > 0:
		perform_action(progress)
	if action == "fall" and remaining > 0:
		tumble.solve(self, dt, smoothstep(0, .12, progress) * (1 - smoothstep(.63, 1, progress)))


# Attack extension peaks at the controller's damage frame. The guard stays
# up through recoil, then releases into the underlying locomotion.
func perform_action(t):
	var envelope = smoothstep(0, .16, t) * (1. - smoothstep(.59, 1., t))
	var arc = sin(PI * t)
	match action:
		"punch":
			var strike = smoothstep(.10, .28, t) * (1. - smoothstep(.32, .61, t))
			grip = envelope
			blend_pose(1, envelope, -.1 - .18 * strike, .52 * strike - .18, 0)
			blend_pose(2, envelope, .1, .18 - .5 * strike)
			blend_pose(3, envelope, .35 + 1.39 * strike, .22 * strike, -.15)
			blend_pose(4, envelope, 1.86 * (1. - strike))
			blend_pose(7, envelope, .48, -.17, .2)
			blend_pose(8, envelope, 1.78)
		"kick":
			var snap = smoothstep(.22, .4, t) * (1. - smoothstep(.46, .67, t))
			blend_pose(1, envelope, .13 + .22 * snap, -.27, -.17)
			blend_pose(2, envelope, -.23, .19)
			blend_pose(9, envelope, 1.12 + .53 * snap)
			blend_pose(10, envelope, -1.55 + 1.49 * snap)
			blend_pose(12, envelope, -.42)
			blend_pose(3, envelope, .53, .16, -.57)
			blend_pose(7, envelope, -.57, 0, .6)
		"hit":
			var recoil = smoothstep(0, .13, t) * (1. - smoothstep(.2, 1., t))
			blend_pose(1, recoil, .52, -.34, .18)
			blend_pose(2, arc, .3, .4)
			blend_pose(3, arc, -.4, 0, -.59)
			blend_pose(7, arc, .38, 0, .52)
		"dodge":
			blend_pose(1, arc, -.53, -.28 * dodge_side, -.36 * dodge_side)
			blend_pose(2, arc, .27, 0, .21 * dodge_side)
			for arm in [3, 7]:
				blend_pose(arm + 1, arc, 1.35)
		"pickup":
			var reach = smoothstep(0, .38, t) * (1. - smoothstep(.43, 1., t))
			blend_pose(1, reach, -1.06)
			blend_pose(2, reach, .28)
			for arm in [3, 7]:
				blend_pose(arm, reach, 1.27, 0, .05 if arm == 3 else -.05)
				blend_pose(arm + 1, reach, .1)
		"throw":
			var release = 1. - smoothstep(.18, 1., t)
			blend_pose(1, arc, -.43, .27)
			for arm in [3, 7]:
				blend_pose(
					arm, release, 1.19 + .93 * smoothstep(0, .27, t), 0, .13 if arm == 3 else -.13
				)
				blend_pose(arm + 1, release, .16)
		"fall":
			# Brace before pushing the torso upright during ragdoll recovery.
			var brace = smoothstep(.52, .7, t) * (1. - smoothstep(.81, 1., t))
			blend_pose(1, brace, -.72)
			for arm in [3, 7]:
				blend_pose(arm, brace, 1.03)
				blend_pose(arm + 1, brace, .45)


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
	for side in 2:
		rig.add_bone("ankle_r" if side == 0 else "ankle_l")
		var knee = 6 + 4 * side
		rig.set_bone_parent(11 + side, knee)
		var ankle = Vector3(-.122 if side == 0 else .122, .08, .004)
		rig.set_bone_rest(11 + side, Transform3D(Basis.IDENTITY, ankle - ORIGINS[knee]))
	rig.reset_bone_poses()
