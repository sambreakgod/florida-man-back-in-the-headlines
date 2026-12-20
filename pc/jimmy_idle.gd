extends RefCounted
signal gesture(index)
const NAMES = ["01 Nose Pick", "02 Bum Scratch", "03 Yawn Stretch Fart and Look Around"]
# Seconds from each clip's start. The preview's audio starts at frame 467.
const CUES = [1.5, 1.65, 167.0 / 30.0]
var clips = []
var tracks = []
var random = RandomNumberGenerator.new()
var bag = []
var index = -1
var elapsed = 0.0
var weight = 0.0
var active = false
var delay = 0.0
var stance = 0.0
var neutral = {}
var neutral_root: Vector3


func setup(player, skeleton):
	for name in NAMES:
		var clip = player.get_animation(name)
		clips.append(clip)
		var channels = {}
		for i in clip.get_track_count():
			var bone = skeleton.find_bone(clip.track_get_path(i).get_subname(0))
			if clip.track_get_type(i) == Animation.TYPE_ROTATION_3D:
				channels[bone] = i
			elif clip.track_get_type(i) == Animation.TYPE_POSITION_3D:
				assert(bone == skeleton.find_bone("mixamorig_Hips"))
				channels[-1] = i
		tracks.append(channels)
	# All three takes begin in the same relaxed pose.
	neutral_root = clips[0].position_track_interpolate(tracks[0][-1], 0)
	for bone in tracks[0]:
		if bone >= 0:
			neutral[bone] = clips[0].rotation_track_interpolate(tracks[0][bone], 0)
	reset()


func reset():
	active = false
	weight = 0.0
	delay = random.randf_range(5, 9)


func advance(dt, allowed):
	if not active or not allowed:
		weight = move_toward(weight, 0, dt * 10)
	if not allowed:
		active = false
		delay = -1
		return
	if not active:
		if delay < 0:
			delay = random.randf_range(5, 9)
		delay -= dt
		if delay > 0:
			return
		if bag.is_empty():
			bag = [0, 1, 2]
		var choice = random.randi_range(0, bag.size() - 1)
		if bag[choice] == index:
			choice = (choice + 1) % bag.size()
		index = bag.pop_at(choice)
		elapsed = 0.0
		active = true
	var previous = elapsed
	elapsed += dt
	if previous < CUES[index] and elapsed >= CUES[index]:
		gesture.emit(index)
	var left = clips[index].length - elapsed
	weight = smoothstep(0, .32, min(elapsed, left))
	if left <= 0:
		reset()


func apply_stance(skeleton, root, height, dt, speed, relaxed):
	# Retain Jimmy's shoulders, wrists and curved fingers through the walk.
	stance = move_toward(stance, 1.0 if relaxed else 0.0, dt * 9)
	if stance <= 0:
		return root
	var still = 1.0 - smoothstep(.05, 1.65, speed)
	for bone in neutral:
		var name = skeleton.get_bone_name(bone)
		var amount = still * .86
		if "Hand" in name or "Curl" in name or "Shoulder" in name:
			amount = 1.0
		elif "Spine" in name or "Arm" in name or "Head" in name:
			amount = lerpf(.28, .75, still)
		var base = skeleton.get_bone_pose_rotation(bone)
		skeleton.set_bone_pose_rotation(bone, base.slerp(neutral[bone], amount * stance))
	return root.lerp(neutral_root + Vector3.BACK * height, still * .86 * stance)


func blend(skeleton, root, height):
	if weight <= 0:
		return root
	var clip = clips[index]
	var channels = tracks[index]
	for bone in channels:
		if bone >= 0:
			var key = clip.rotation_track_interpolate(channels[bone], elapsed)
			skeleton.set_bone_pose_rotation(
				bone, skeleton.get_bone_pose_rotation(bone).slerp(key, weight)
			)
	var sample = clip.position_track_interpolate(channels[-1], elapsed)
	sample.z += height
	return root.lerp(sample, weight)
