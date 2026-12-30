extends RefCounted
# Visual-only, bounded two-bone foot planting for Jimmy's procedural walk.
# The game capsule and the original imported run are never moved by this solver.
const MAX_SLIDE = .16
const MAX_LIFT = .13
var skeleton: Skeleton3D
var chains = []
var anchors = [Vector3.ZERO, Vector3.ZERO]
var planted = [false, false]
var phases = [-1.0, -1.0]
var correction = [0.0, 0.0]
# Small diagnostic values used by the locomotion acceptance test.
var raw_slide = [0.0, 0.0]
var residual_slide = [0.0, 0.0]


func setup(rig: Skeleton3D):
	skeleton = rig
	for side in ["Left", "Right"]:
		var chain = []
		for suffix in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			chain.append(skeleton.find_bone("mixamorig_" + side + suffix))
		chains.append(chain)


func reset():
	for side in 2:
		planted[side] = false
		phases[side] = -1.0
		correction[side] = 0.0
		raw_slide[side] = 0.0
		residual_slide[side] = 0.0


func apply(gait, space: PhysicsDirectSpaceState3D, floor_y: float, strength: float):
	if strength <= .01 or not space:
		reset()
		return
	skeleton.force_update_all_bone_transforms()
	for side in 2:
		var t = fposmod(gait.cycle + .5 * side, 1.)
		var fresh = phases[side] < 0. or t < phases[side]
		phases[side] = t
		correction[side] = 0.0
		raw_slide[side] = 0.0
		residual_slide[side] = 0.0
		if t >= gait.support:
			planted[side] = false
			continue
		var chain = chains[side]
		var ankle = skeleton.to_global(skeleton.get_bone_global_pose(chain[2]).origin)
		if fresh:
			anchors[side] = ankle
			planted[side] = true
		if not planted[side]:
			continue
		# Fade in after heel strike and out before the toe leaves the ground.
		var envelope = (
			smoothstep(0., .075, t) * (1. - smoothstep(gait.support - .11, gait.support, t))
		)
		var delta = anchors[side] - ankle
		delta.y = 0.
		# A sharp turn, teleport or slipping on an obstacle must not drag a leg.
		if delta.length() > .29:
			planted[side] = false
			continue
		var target = ankle + delta.limit_length(MAX_SLIDE)
		var query = PhysicsRayQueryParameters3D.create(
			Vector3(target.x, floor_y + .42, target.z),
			Vector3(target.x, floor_y - .28, target.z), 1
		)
		var hit = space.intersect_ray(query)
		if hit.is_empty() or hit.normal.y < .65 or absf(hit.position.y - floor_y) > .22:
			planted[side] = false
			continue
		var toe = skeleton.to_global(skeleton.get_bone_global_pose(chain[3]).origin)
		# Preserve the rolling ankle's height above its toe, and bound corrections
		# on uneven scenery rather than moving the collision body.
		var sole = maxf(.10, ankle.y - toe.y + .012)
		target.y = ankle.y + clampf(hit.position.y + sole - ankle.y, -MAX_LIFT, MAX_LIFT)
		target = ankle.lerp(target, envelope * strength)
		solve(chain, skeleton.to_local(target))
		var solved = skeleton.to_global(skeleton.get_bone_global_pose(chain[2]).origin)
		correction[side] = ankle.distance_to(solved)
		raw_slide[side] = delta.length()
		residual_slide[side] = Vector2(
			anchors[side].x - solved.x, anchors[side].z - solved.z
		).length()


func solve(chain, target: Vector3):
	var thigh: int = chain[0]
	var shin: int = chain[1]
	var foot: int = chain[2]
	var hip = skeleton.get_bone_global_pose(thigh).origin
	var knee = skeleton.get_bone_global_pose(shin).origin
	var ankle = skeleton.get_bone_global_pose(foot).origin
	var foot_basis = skeleton.get_bone_global_pose(foot).basis.get_rotation_quaternion()
	var upper = hip.distance_to(knee)
	var lower = knee.distance_to(ankle)
	var reach = target - hip
	if reach.length_squared() < .000001 or upper < .01 or lower < .01:
		return
	var axis = reach.normalized()
	var distance = clampf(reach.length(), absf(upper - lower) + .003, upper + lower - .003)
	var along = (upper * upper - lower * lower + distance * distance) / (2. * distance)
	var pole = knee - hip
	pole -= axis * pole.dot(axis)
	if pole.length_squared() < .00001:
		return
	var offset = sqrt(maxf(0., upper * upper - along * along))
	var next_knee = hip + axis * along + pole.normalized() * offset
	var next_ankle = hip + axis * distance
	aim(thigh, knee - hip, next_knee - hip)
	skeleton.force_update_all_bone_transforms()
	knee = skeleton.get_bone_global_pose(shin).origin
	ankle = skeleton.get_bone_global_pose(foot).origin
	aim(shin, ankle - knee, next_ankle - knee)
	skeleton.force_update_all_bone_transforms()
	# Keep the animated heel/toe roll instead of inheriting the knee correction.
	set_world_rotation(foot, foot_basis)
	skeleton.force_update_all_bone_transforms()


func aim(bone: int, from: Vector3, toward: Vector3):
	if from.length_squared() < .000001 or toward.length_squared() < .000001:
		return
	var current = skeleton.get_bone_global_pose(bone).basis.get_rotation_quaternion()
	set_world_rotation(bone, Quaternion(from.normalized(), toward.normalized()) * current)


func set_world_rotation(bone: int, orientation: Quaternion):
	var parent = skeleton.get_bone_parent(bone)
	var parent_q = skeleton.get_bone_global_pose(parent).basis.get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(bone, (parent_q.inverse() * orientation).normalized())
