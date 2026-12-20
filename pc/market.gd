extends Node3D
# A reaction is one initial hit and its physical consequences. Descendants
# share a record, even if two pressure waves reach the same display.
const DisplayArt = preload("res://market_art.gd")
const START = Vector3(-37.6, .1, 21.6)
const FUSES = {"melons": .11, "fizz": .34, "rockets": .64}
const RADIUS = {"fizz": 3.45, "rockets": 4.25}
const RESTOCK = 28.
const SITES = [
	# Kind, X, Z, direction of the front panel in degrees.
	["melons", -33., 21.6, -90],
	["fizz", -29.7, 21.6, -67],
	["rockets", -27.7, 23.8, -78],
	["fizz", -25.3, 26.6, -90],
	["rockets", -23.4, 29., -110],
	# The kiosk near Jimmy, the pool, the back of the bar and the north road.
	["fizz", -13.1, 4.1, 0],
	["rockets", -16.3, 4.3, 0],
	["melons", -10., 4.15, 0],
	["melons", 13., 29.8, 0],
	["fizz", 16., 29.8, 0],
	["rockets", 19., 29.5, 0],
	["rockets", 32.8, 12.5, -90],
	["fizz", 32.8, 15.6, -90],
	["melons", 32.8, 18.65, -90],
	["fizz", 9., -23., 180],
	["rockets", 6., -23., 180],
	["melons", 3., -23., 180],
	# Beyond blast range. Loose objects can bridge this gap.
	["fizz", -17.65, 29., -90]
]
var game
var stalls = []
var pending = {}
var empty = {}
var moving = {}
var bird
var spare
var art = DisplayArt.new()


func setup(world):
	game = world
	add_child(art)
	art.fairground()
	for row in SITES:
		var stand = StaticBody3D.new()
		add_child(stand)
		stand.position = Vector3(row[1], 0, row[2])
		stand.rotation_degrees.y = row[3]
		stand.set_meta("stock", row[0])
		Art.box(stand, Vector3(0, .77, 0), Vector3(1.58, 1.52, .99))
		art.display(stand, row[0])
		stalls.append(stand)
	bird = prop("flamingo", START + Vector3(1.38, .61, 0))
	spare = prop("tyre", Vector3(-21., .22, 24.4))


func prop(kind, point):
	var item = preload("res://prop.tscn").instantiate()
	item.game = game
	item.kind = kind
	item.position = point
	game.props.append(item)
	game.add_child(item)
	return item


func new_chain(source, mode):
	return {
		"source": source,
		"mode": mode,
		"look": game.crazy.look,
		"run": game.crazy.run_id,
		"path": [],
		"alerted": false
	}


func _physics_process(dt):
	for item in moving.keys():
		var track = moving[item]
		track.time -= dt
		if track.time <= 0 or item == game.player.carried:
			moving.erase(item)
		else:
			track.velocity = item.linear_velocity
	for stand in pending.keys():
		var event = pending[stand]
		event.time -= dt
		if event.time <= 0:
			pending.erase(stand)
			pop(stand, event)
		else:
			var mesh = stand.get_child(1)
			mesh.rotation.z = .076 * sin(61. * event.time)
	for stand in empty.keys():
		empty[stand] -= dt
		if empty[stand] <= 0:
			if clear_to_restock(stand):
				restore(stand)
			else:
				empty[stand] = 2.


func clear_to_restock(stand):
	var query = PhysicsShapeQueryParameters3D.new()
	var box = stand.get_child(0)
	query.shape = box.shape
	query.transform = box.global_transform
	query.collision_mask = 2 | 4 | 8
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func restore(stand):
	empty.erase(stand)
	stand.get_child(1).rotation.z = 0.
	stand.collision_layer = 1
	stand.show()


func swing(origin, aim, attack):
	var query = PhysicsRayQueryParameters3D.create(
		origin + Vector3.UP, origin + Vector3.UP + aim * 2., 1
	)
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider in stalls:
		game.crazy.add(attack)
		return strike(hit.collider, aim, new_chain(attack, "melee"))
	return false


# Held or casually dropped items have no attribution. Remember pre-impact
# velocity because the solver can bring a thrown prop to rest in one step.
func track(item, chain, velocity):
	# A prop held still can report sleeping until the next physics step,
	# even with its release velocity already set. Keep attribution until expiry.
	moving[item] = {"chain": chain, "velocity": velocity, "time": 2.8}


func contact(item, body):
	if not item in moving or item == game.player.carried:
		return
	var hit = moving[item]
	var v = hit.velocity
	if v.length() < 2.6:
		return
	if body in stalls:
		moving.erase(item)
		strike(body, v, hit.chain, item.kind if hit.chain.path else "")
	elif body in game.props and body != game.player.carried and not body in moving:
		track(body, hit.chain, body.linear_velocity)


func strike(stand, direction, chain, via = ""):
	if stand in pending or stand in empty:
		return false
	var kind = stand.get_meta("stock")
	var flat = Vector3(direction.x, 0, direction.z).normalized()
	if flat.is_zero_approx():
		flat = -stand.basis.z
	pending[stand] = {"time": FUSES[kind], "chain": chain, "dir": flat}
	# Contacts can arrive during the physics query flush.
	stand.set_deferred("collision_layer", 0)
	chain.path.append(kind)
	game.crazy.link(chain, kind, via)
	if kind == "rockets":
		art.fuse.call_deferred(stand.position)
	game.audio.cue("thump")
	return true


func pop(stand, event):
	var kind = stand.get_meta("stock")
	var pos = stand.position
	stand.hide()
	empty[stand] = RESTOCK
	art.shatter(pos, kind, event.dir)
	var chain = event.chain
	if kind == "melons":
		game.audio.cue("splat")
		launch_melon(pos, event.dir, chain)
		return
	var fireworks = kind == "rockets"
	game.audio.cue("salute" if fireworks else "fizz")
	if fireworks:
		if not chain.alerted:
			chain.alerted = true
			game.alert(pos)
		if reaches(pos, game.player.position, 2.7):
			game.crazy.burn = 9.
			game.crazy.singed(chain)
	var radius = RADIUS[kind]
	for other in stalls:
		if (
			other != stand
			and not other in pending
			and not other in empty
			and reaches(pos, other.position, radius, other)
		):
			strike(other, other.position - pos, chain)
	for prop in game.props:
		if prop == game.player.carried or not reaches(pos, prop.position, radius):
			continue
		var dir = prop.position - pos
		var force = 9.5 * (1. - .55 * dir.length() / radius)
		var velocity = (Vector3(dir.x, 0, dir.z).normalized() + Vector3.UP * .55) * force
		prop.apply_central_impulse(velocity * prop.mass)
		track(prop, chain, velocity)
	for post in game.park.mailboxes:
		if post.freeze and reaches(pos, post.position, radius):
			post.freeze = false
			post.apply_central_impulse(((post.position - pos).normalized() + Vector3.UP) * 34.)
			post.apply_torque_impulse(Vector3(2., 0., 5.))
			game.crazy.airmail(chain)


func reaches(pos, target, radius, end_body = null):
	var from = pos + Vector3.UP * .82
	var to = target + Vector3.UP * .82
	if from.distance_to(to) > radius:
		return false
	var ray = PhysicsRayQueryParameters3D.create(from, to, 1)
	var hit = get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit or hit.collider == end_body


func launch_melon(pos, dir, chain):
	# The fruit must actually hit the next stand. Aim across the crate to
	# change its course, or hit the side and watch it miss.
	var melon = RigidBody3D.new()
	melon.mass = 3.
	melon.position = pos + Vector3.UP * 1.12
	melon.collision_layer = 0
	melon.collision_mask = 1
	melon.continuous_cd = true
	melon.contact_monitor = true
	melon.max_contacts_reported = 2
	var shape = CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = .225
	melon.add_child(shape)
	add_child(melon)
	art.melon(melon, Vector3.ZERO, .48)
	melon.linear_velocity = dir * 9.8 + Vector3.UP * .94
	melon.angular_velocity = Vector3(.5, 3., 8.)
	melon.body_entered.connect(on_melon_hit.bind(melon, dir, chain), CONNECT_ONE_SHOT)


func on_melon_hit(body, melon, dir, chain):
	if body in stalls:
		strike(body, dir, chain, "melon")
	art.pulp.call_deferred(melon.position)
	melon.queue_free()
