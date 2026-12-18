extends RefCounted
# Position-based ragdoll in actor space. The gameplay capsule handles world translation.
var points = []
var previous = []
var links = []
var rest = []
const TIPS = [1, 2, 11, 4, 12, 6, 13, 8, 14, 10, 15]


func begin(body, impact):
	points.clear()
	previous.clear()
	links.clear()
	rest = body.ORIGINS.duplicate()
	rest.append_array(
		[
			Vector3(0, 1.77, 0),
			Vector3(-.24, .86, 0),
			Vector3(-.12, .08, 0),
			Vector3(.24, .86, 0),
			Vector3(.12, .08, 0)
		]
	)
	for i in rest.size():
		var joint = i if i < 11 else [2, 4, 6, 8, 10][i - 11]
		var pose = body.rig.get_bone_global_pose(joint)
		var point = pose * (rest[i] - rest[joint])
		points.append(point)
		var push = impact.limit_length(7) * (.012 * point.y)
		previous.append(point - push - Vector3(.008 * sin(i), .012, 0))
	for i in TIPS.size():
		link(i, TIPS[i])
	for pair in [
		[0, 5],
		[0, 9],
		[5, 9],
		[3, 7],
		[0, 3],
		[0, 7],
		[1, 3],
		[1, 7],
		[2, 3],
		[2, 7],
		[0, 2],
		[5, 7],
		[3, 9]
	]:
		link(pair[0], pair[1])


func link(a, b):
	links.append([a, b, rest[a].distance_to(rest[b])])


func solve(body, dt, weight):
	for i in points.size():
		var point = points[i]
		var delta = (point - previous[i]) * (.71 if point.y < .109 else .975)
		previous[i] = point
		points[i] = point + delta + Vector3.DOWN * 15 * dt * dt
	for iteration in 8:
		for edge in links:
			var a = edge[0]
			var b = edge[1]
			var vector = points[b] - points[a]
			var correction = vector.normalized() * (vector.length() - edge[2]) * .5
			points[a] += correction
			points[b] -= correction
		for i in points.size():
			points[i].y = maxf(.105, points[i].y)
		points[0].x = clampf(points[0].x, -.37, .37)
		points[0].z = clampf(points[0].z, -.37, .37)
	body.rig.set_bone_pose_position(0, body.rig.get_bone_pose_position(0).lerp(points[0], weight))
	var rotations = []
	for i in TIPS.size():
		var a = (rest[TIPS[i]] - rest[i]).normalized()
		var b = (points[TIPS[i]] - points[i]).normalized()
		var rotation = Quaternion(a, b)
		rotations.append(rotation)
		if i > 0:
			rotation = rotations[body.PARENTS[i]].inverse() * rotation
		body.rig.set_bone_pose_rotation(
			i, body.rig.get_bone_pose_rotation(i).slerp(rotation, weight)
		)
