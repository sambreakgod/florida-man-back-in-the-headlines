extends RefCounted
# Bone IDs match tools/rig.py. The first eleven stay compatible with tumble.
const WRIST = Vector3(.239, .957, -.026)
const KNUCKLES = [
	Vector3(.235, .941, -.049),
	Vector3(.229, .866, -.074),
	Vector3(.236, .862, -.046),
	Vector3(.24, .862, -.021),
	Vector3(.241, .87, .001)
]
var time = 0.
var since = 0.
var state = ""
var eyes = []
var brows = []
var phone
var blink_period
var hands = [0., 0.]
var look = 0.
var expression = 0.
var targets = [Vector3.ZERO, Vector3.ZERO]
var pitches = [0., 0.]
var poses = [0., 0.]
var previous = {}
var transition = {}


func bone(rig, name, parent, origin):
	var index = rig.get_bone_count()
	rig.add_bone(name)
	rig.set_bone_parent(index, parent)
	rig.set_bone_rest(
		index, Transform3D(Basis.IDENTITY, origin - rig.get_bone_global_rest(parent).origin)
	)


func bind(body):
	var rig = body.rig
	time = fmod(float(body.style.hash()), 61.) * .127
	blink_period = 2.94 + fmod(time, 1.87)
	for i in 2:
		bone(rig, "wrist" + str(i), 4 + 4 * i, WRIST * Vector3(2 * i - 1, 1, 1))
	for i in 2:
		bone(rig, "lid" + str(i), 2, Vector3((2 * i - 1) * .034, 1.66, -.123))
	bone(rig, "jaw", 2, Vector3(0, 1.619, -.038))
	for i in 2:
		bone(rig, "toe" + str(i), 11 + i, Vector3((2 * i - 1) * .145, .035, -.125))
	for i in 2:
		for digit in 5:
			var tip = KNUCKLES[digit] * Vector3(2 * i - 1, 1, 1)
			for segment in 3:
				var parent = 13 + i if segment == 0 else rig.get_bone_count() - 1
				bone(rig, "digit_%d_%d_%d" % [i, digit, segment], parent, tip)
				tip += Vector3(
					(1 - 2 * i) * (.022 if digit == 0 else .007), -.023, -.019 if digit == 0 else 0.
				)
	rig.reset_bone_poses()
	var socket = BoneAttachment3D.new()
	rig.add_child(socket)
	socket.bone_name = "wrist0"
	phone = Art.joint(socket, Vector3(.022, -.092, 0))
	Art.piece(phone, Vector3.ZERO, Vector3(.015, .137, .069), "262528")
	Art.piece(phone, Vector3(.009, 0, 0), Vector3(.005, .122, .059), "475860")
	phone.hide()
	if body.style == "Burt":
		var watch = BoneAttachment3D.new()
		rig.add_child(watch)
		watch.bone_name = "elbow_l"
		Art.piece(watch, Vector3(.003, -.208, -.024), Vector3(.084, .036, .083), "3a2c22", "tube")
		Art.piece(watch, Vector3(.005, -.208, -.062), Vector3(.043, .044, .012), "aba295", "egg")
	elif body.get_parent().deputy:
		var radio = BoneAttachment3D.new()
		rig.add_child(radio)
		radio.bone_name = "chest"
		Art.piece(radio, Vector3(-.096, .342, -.149), Vector3(.068, .109, .052), "292a26")
		Art.piece(radio, Vector3(-.118, .437, -.149), Vector3(.008, .12, .008), "151615", "tube")
		for j in 4:
			Art.piece(
				radio, Vector3(-.096, .348 + j * .009, -.177), Vector3(.052, .004, .004), "525456"
			)


func face(body, head):
	for side in [-1, 1]:
		var eye = Art.joint(head, Vector3(side * .035, .125, -.127))
		eyes.append(eye)
		Art.piece(eye, Vector3.ZERO, Vector3(.029, .016, .024), "e2d9bf", "egg")
		Art.piece(eye, Vector3(0, 0, -.012), Vector3(.011, .011, .006), "30231d", "egg")
		var brow = Art.piece(
			head, Vector3(side * .035, .144, -.132), Vector3(.044, .008, .009), body.hair, "egg"
		)
		brows.append(brow)


func animate(body, dt):
	var actor = body.get_parent()
	time += dt
	if state != actor.state:
		transition = previous.duplicate()
		state = actor.state
		since = 0.
	since += dt
	var falling = body.remaining > 0 and body.action == "fall"
	var chatting = state in ["talk", "report"] and actor.stun <= 0
	expression = move_toward(expression, float(chatting), dt * 6)
	var beat = sin(7. * since + .7 * sin(3. * since) + time * .9)
	var blink = 1. - smoothstep(.008, .09, absf(fmod(time, blink_period) - .14))
	if falling:
		blink = smoothstep(.22, .48, body.remaining)
	var delta = actor.to_local(actor.game.player.global_position)
	var attention = (
		state in ["talk", "fight", "report", "chase"] or (delta.length() < 4 and delta.z < 0)
	)
	var aim = clampf(atan2(-delta.x, -delta.z), -.86, .86) if attention else .29 * sin(time * 1.25)
	if state == "flee":
		aim = .98 * smoothstep(.36, .82, sin(since * 3))
	look = lerpf(look, aim, 1 - exp(-dt * 8))
	body.blend_pose(
		2, .8, .051 * sin(2 * time) + expression * .11 * beat, look, .075 * sin(time * 1.82)
	)
	body.pose(17, -expression * (.071 + .043 * sin(23 * time) + .027 * beat))
	for i in 2:
		eyes[i].scale.y = 1. - blink * .96
		eyes[i].get_child(1).position.x = clampf(look * .004, -.003, .003)
		brows[i].position.y = .144 + expression * .006 * (1 + beat)
		brows[i].rotation.z = (2 * i - 1) * (.15 + .2 * expression * beat)
		var lid = body.rig.get_bone_rest(15 + i).origin
		body.rig.set_bone_pose_position(15 + i, lid - Vector3.UP * .011 * blink)
		body.pose(
			18 + i,
			(
				.24
				* body.gait.weight
				* sin(PI * clampf((fposmod(body.gait.cycle + i * .5, 1.) - .41) / .22, 0, 1))
			)
		)
		poses[i] = 0.
		hands[i] = .16 + .16 * body.stride
		body.pose(13 + i, .07 * sin(time * 2 + i), 0, .06 * (2 * i - 1))
	if actor.stun <= 0:
		choreograph(body, beat)
	for i in 2:
		var arm = 3 + 4 * i
		var anchor = body.ORIGINS[arm] - body.ORIGINS[1]
		anchor.y += .008 * sin(body.breath) + .013 * poses[i]
		body.rig.set_bone_pose_position(arm, anchor)
		if poses[i] > 0:
			reach(body, i)
		var curl = hands[i]
		if body.action == "punch" and body.remaining > 0:
			curl = .94
		for digit in 5:
			var amount = curl * (.8 + .07 * digit)
			if digit == 0:
				amount *= .38
			for joint in 3:
				body.pose(
					20 + i * 15 + digit * 3 + joint,
					0,
					0,
					(1 - 2 * i) * amount * [.64, 1.08, .56][joint]
				)
	# Carry the last pose through abrupt AI changes, without delaying hits.
	for joint in [1, 2, 3, 4, 7, 8, 13, 14]:
		var q = body.rig.get_bone_pose_rotation(joint)
		if since < .23 and transition.has(joint) and actor.stun <= 0:
			q = transition[joint].slerp(q, smoothstep(0, .23, since))
			body.rig.set_bone_pose_rotation(joint, q)
		previous[joint] = q
	phone.visible = state == "report" and poses[0] > .72 and actor.stun <= 0


func hand(i, at, pitch, curl, weight):
	targets[i] = at
	pitches[i] = pitch
	hands[i] = lerpf(hands[i], curl, weight)
	poses[i] = weight


# The gesture envelope also leaves time for a return to locomotion.
func choreograph(body, beat):
	var actor = body.get_parent()
	var amount = smoothstep(0, .39, since) * smoothstep(0, .32, actor.timer)
	match state:
		"report":
			hand(0, Vector3(-.152, 1.54, -.054), 2.89, .54, amount)
			body.blend_pose(2, amount, -.1, .14, .16)
		"talk":
			var emphasis = .5 + .5 * beat
			hand(
				0,
				Vector3(-.22 - .09 * emphasis, 1.25 + .17 * emphasis, -.34),
				1.95 + .39 * beat,
				.08,
				amount
			)
			hand(1, Vector3(.27, 1.24, -.33), 1.94, .13, amount * (.6 - .4 * beat))
			body.blend_pose(1, amount, -.08 - .04 * beat, .11 * sin(since * 4.))
		"fight":
			for i in 2:
				hand(
					i,
					Vector3((2 * i - 1) * .159, 1.416 + .035 * beat, -.27 - .06 * i),
					2.59,
					.92,
					amount
				)
		"idle", "inspect":
			var delay = fposmod(time - since, .78)
			amount = (
				smoothstep(delay, delay + .54, since) * smoothstep(0, .3 + delay * .47, actor.timer)
			)
			var sweep = sin(since * 4. + time * .53)
			match body.style:
				"Burt":  # Check the time, tap the wrist.
					body.blend_pose(2, amount, -.61, .09)
					hand(1, Vector3(.048, 1.26, -.31), 1.76, .35, amount)
					hand(0, Vector3(-.032, 1.36 + .025 * sweep, -.295), .4, .13, amount)
				"Darla":  # Shade her eyes and survey the lane.
					hand(0, Vector3(-.088 + .016 * sweep, 1.687, -.198), 2.28, .12, amount)
					body.blend_pose(1, amount, .04, .32 * sin(since * 1.69))
				"Skip":
					hand(1, Vector3(.148, 1.57 + .025 * sweep, -.078), 2.87, .44, amount)
					body.blend_pose(2, amount, -.17, -.21, -.13 + .06 * sweep)
				"Moe":
					hand(0, Vector3(-.21, 1., -.151), .08, .17, amount)
					hand(1, Vector3(.24, 1.01, -.172), .07, .21, amount)
					body.blend_pose(1, amount, .11, 0, .17 * sin(since * 2.1))
				"June":
					hand(
						1, Vector3(.18, 1.368, -.245 + .056 * sweep), 2.6 + .38 * sweep, .02, amount
					)
					body.blend_pose(2, amount, .14, -.18)
				_:  # Officers check the shoulder radio.
					hand(1, Vector3(-.025, 1.302, -.21), 2.19, .57, amount)
					body.blend_pose(2, amount, -.28, .54)
	if body.action == "disgust" and body.remaining > 0:
		var recoil = sin(PI * body.remaining / body.duration)
		hand(0, Vector3(-.078, 1.515, -.224), 2.66, .23, recoil)
		body.blend_pose(1, recoil, .23, -.18)


# Analytic two-link arm solve in chest space, with an outward elbow pole.
func reach(body, i):
	var rig = body.rig
	var arm = 3 + 4 * i
	var side = 2 * i - 1
	var origin = rig.get_bone_pose_position(arm) + body.ORIGINS[1]
	var delta = targets[i] - origin
	var upper = rig.get_bone_rest(arm + 1).origin
	var lower = rig.get_bone_rest(13 + i).origin
	var length = clampf(delta.length(), .045, upper.length() + lower.length() - .001)
	var axis = delta.normalized()
	var pole = Vector3(side * .58, -1, .36).slide(axis).normalized()
	var along = (length * length + upper.length_squared() - lower.length_squared()) / (2 * length)
	var elbow = axis * along + pole * sqrt(maxf(0, upper.length_squared() - along * along))
	var first = Quaternion(upper.normalized(), elbow.normalized())
	var forearm = (axis * length - elbow).normalized()
	# Bend from the upper arm frame so elbow twists remain continuous.
	var second = Quaternion(first * lower.normalized(), forearm) * first
	var wrist = Quaternion.from_euler(Vector3(pitches[i], side * .38, 0))
	if state == "idle" and body.style == "Darla" and i == 0:
		wrist = Quaternion(Vector3.DOWN, Vector3(.79, .56, -.24).normalized())
	for pair in [
		[arm, first], [arm + 1, first.inverse() * second], [13 + i, second.inverse() * wrist]
	]:
		var base = rig.get_bone_pose_rotation(pair[0])
		rig.set_bone_pose_rotation(pair[0], base.slerp(pair[1], poses[i]))
