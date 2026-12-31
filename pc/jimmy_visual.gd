extends "res://figure.gd"
# The lightweight motion skeleton drives the same actions as residents.
# Its rotations are converted to each Mixamo bone's local rest axes.
const LINKS = {
	"Hips": 0,
	"Spine": 1,
	"Head": 2,
	"LeftArm": 3,
	"LeftForeArm": 4,
	"LeftUpLeg": 5,
	"LeftLeg": 6,
	"RightArm": 7,
	"RightForeArm": 8,
	"RightUpLeg": 9,
	"RightLeg": 10,
	"LeftFoot": 11,
	"RightFoot": 12
}
var idle = preload("res://jimmy_idle.gd").new()
var model = preload("res://jimmy_model.scn").instantiate()
var skeleton: Skeleton3D
var run: Animation
var run_time = 0.0
var mix = 0.0
var feet = preload("res://jimmy_feet.gd").new()
var run_cycle = 0.0
var ground_sampled = false
var travel = Vector3.ZERO
var turn_speed = 0.0
var ground_space: PhysicsDirectSpaceState3D
var floor_y = 0.0
var locomotion_speed = 0.0
var previous_speed = 0.0
var body_pitch = 0.0
var body_bank = 0.0
var tracks = {}
var links = []
var hips
var root_track
var axes: Basis
var seated = false
var digits = []
var steer = 0.0
var driving_pitch = 0.0
# Contact frames measured on the two-stride run, expressed in cycle fractions.
const CONTACTS = [.154, .399, .611, .858]
var outfit = Node3D.new()
var clothes = preload("res://costumes.gd").new()


func _ready():
	setup_motion()
	gait.upper = .399
	gait.lower = .336
	gait.player_profile = true
	add_child(model)
	add_child(outfit)
	skeleton = model.get_node("Armature/Skeleton3D")
	axes = model.basis * model.get_node("Armature").basis
	idle.setup(model.get_node("AnimationPlayer"), skeleton)
	run = model.get_node("AnimationPlayer").get_animation("Drunk Run Forward")
	hips = skeleton.find_bone("mixamorig_Hips")
	for i in run.get_track_count():
		var bone = skeleton.find_bone(run.track_get_path(i).get_subname(0))
		if run.track_get_type(i) == Animation.TYPE_ROTATION_3D:
			tracks[bone] = i
		elif bone == hips and run.track_get_type(i) == Animation.TYPE_POSITION_3D:
			root_track = i
	for i in skeleton.get_bone_count():
		var joint = skeleton.get_bone_name(i)
		if "Curl" in joint:
			var angle = [.82, 1.23, .62][int(joint.right(1))]
			digits.append([i, -angle if joint.begins_with("Left") else angle])
	for name in LINKS:
		var bone = skeleton.find_bone("mixamorig_" + name)
		var parent = skeleton.get_bone_parent(bone)
		var basis = axes
		if parent >= 0:
			basis *= skeleton.get_bone_global_rest(parent).basis
		var correction = Quaternion.IDENTITY
		var arm = Quaternion(Vector3.BACK, 1.37 if name.begins_with("Left") else -1.37)
		if name.ends_with("Arm") and not name.ends_with("ForeArm"):
			correction = arm
		elif name.ends_with("ForeArm"):
			basis = Basis(arm) * basis
		links.append([bone, LINKS[name], basis.get_rotation_quaternion(), correction])
	feet.setup(skeleton)
	clothes.setup(self)
	animate(0, 0)


# Only the real player supplies displacement from move_and_slide. The garage
# and vehicle previews do not raycast against the gameplay world.
func sample_ground(
	displacement: Vector3, turn: float, space: PhysicsDirectSpaceState3D, height: float
):
	ground_sampled = true
	travel = displacement
	turn_speed = turn
	ground_space = space
	floor_y = height


func animate(dt, speed, air = false, duck = false, holding = false):
	var sampled = ground_sampled
	ground_sampled = false
	if sampled and dt > 0. and not air and not seated and travel.length() < .35:
		speed = Vector2(travel.x, travel.z).length() / dt
	locomotion_speed = speed
	var old_cycle = gait.cycle
	super.animate(dt, speed, air, duck, holding)
	# Add small acceleration and turn reactions to the visual torso only.
	var upright = not (seated or air or remaining > 0 or idle.weight > .1)
	var acceleration = clampf((speed - previous_speed) / maxf(dt, .001), -26., 26.)
	var smoothing = 1. - exp(-dt * 12.)
	body_pitch = lerpf(
		body_pitch, -acceleration * .004 if upright and sampled else 0., smoothing
	)
	body_bank = lerpf(
		body_bank,
		clampf(-turn_speed * .014, -.14, .14) * gait.weight if upright and sampled else 0.,
		smoothing
	)
	previous_speed = speed
	if upright:
		var torso = rig.get_bone_pose_rotation(1)
		rig.set_bone_pose_rotation(1, torso * Quaternion.from_euler(Vector3(body_pitch, 0., body_bank)))
	if seated:
		rig.set_bone_pose_position(0, ORIGINS[0] + Vector3(0, -.12, 0))
		pose(1, -.23 + driving_pitch, steer * .17, steer * .15)
		pose(2, .16, steer * .23, -steer * .06)
		grip = .73
		for i in [3, 7]:
			pose(i, 1.08 + (.22 if i == 3 else -.22) * steer, 0, .12 if i == 3 else -.12)
			pose(i + 1, .58)
			pose(i + 2, 1.49)
			pose(i + 3, -1.54)
			pose(11 if i == 3 else 12, .045)
	# Align the imported two-stride clip to the procedural heel strikes.
	# A hidden run clock must not spin freely while Jimmy stands still.
	var phase_delta = fposmod(gait.cycle - old_cycle, 1.)
	run_cycle = fposmod(run_cycle + phase_delta, 2.)
	var step = int(run_cycle * 2.)
	var fraction = fposmod(run_cycle * 2., 1.)
	var end = CONTACTS[(step + 1) % 4] + (1. if step == 3 else 0.)
	run_time = fposmod(lerpf(CONTACTS[step], end, fraction), 1.) * run.length
	var moving = not seated and not (air or duck or holding or remaining > 0)
	var target_mix = smoothstep(1.95, 3.8, speed) if moving else 0.
	mix = move_toward(mix, target_mix, dt * (7. if moving else 12.))
	# Gait contacts drive both clips, so transitions cannot double-play steps.
	if seated or air or remaining > 0:
		footfall = false
	skeleton.reset_bone_poses()
	for link in links:
		var axis = link[2]
		var turn = rig.get_bone_pose_rotation(link[1]) * link[3]
		skeleton.set_bone_pose_rotation(
			link[0],
			(
				axis.inverse()
				* turn
				* axis
				* skeleton.get_bone_rest(link[0]).basis.get_rotation_quaternion()
			)
		)
	var offset = rig.get_bone_pose_position(0) - ORIGINS[0]
	var root = skeleton.get_bone_rest(hips).origin + axes.inverse() * offset
	var relaxed = not (seated or air or duck or holding or remaining > 0)
	root = idle.apply_stance(skeleton, root, model.position.y, dt, speed, relaxed)
	if mix > 0:
		for bone in tracks:
			var key = run.rotation_track_interpolate(tracks[bone], run_time)
			skeleton.set_bone_pose_rotation(
				bone, skeleton.get_bone_pose_rotation(bone).slerp(key, mix)
			)
		var sample = run.position_track_interpolate(root_track, run_time)
		sample.z += model.position.y
		root = root.lerp(sample, mix)
	if grip > 0:
		for digit in digits:
			if one_hand and digit[1] > 0:
				continue
			var rest = skeleton.get_bone_rest(digit[0]).basis.get_rotation_quaternion()
			skeleton.set_bone_pose_rotation(
				digit[0], rest * Quaternion(Vector3.BACK, grip * digit[1])
			)
	root = idle.blend(skeleton, root, model.position.y)
	skeleton.set_bone_pose_position(hips, root)
	var plant = (1. - smoothstep(.03, .30, mix)) * gait.weight
	plant *= 1. - smoothstep(2., 6., absf(turn_speed))
	if (
		sampled
		and upright
		and not idle.active
		and idle.weight <= .01
		and gait.flight < .05
		and travel.length() < .35
	):
		feet.apply(gait, ground_space, floor_y, plant)
	else:
		feet.reset()
	ground_space = null
	outfit.position = axes * (root - skeleton.get_bone_rest(hips).origin)
	clothes.animate(dt, air, seated, speed)


func ride_mower(active):
	idle.reset()
	feet.reset()
	ground_sampled = false
	idle.stance = 0.0
	steer = 0.
	driving_pitch = 0.
	seated = active
	mix = 0
	if not active:
		transform = Transform3D.IDENTITY
	animate(0, 0)


func bottle_socket():
	skeleton.force_update_all_bone_transforms()
	var wrist = skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_LeftHand"))
	var finger = skeleton.get_bone_global_pose(skeleton.find_bone("LeftCurl_10_0"))
	return skeleton.to_global(wrist.origin.lerp(finger.origin, .81)) + global_basis.x * .044
