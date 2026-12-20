extends CharacterBody3D
var game
var title
var line
var temper
var home
var skin
var state = "idle"
var timer = 1.0
var cooldown = 0.0
var windup = 0.0
var repath = 0.0
var goal = Vector3.ZERO
var path = PackedVector2Array()
var hp = 80
var stun = 0.0
var deputy = false
var talk_count = 0
var reported = false


func _ready():
	home = position
	collision_layer = 2
	collision_mask = 9
	Art.capsule(self)
	skin = preload("res://figure.tscn").instantiate()
	skin.shirt = (
		"97784f" if deputy else ["975942", "4f7579", "69435d", "728257", "b89864"][get_index() % 5]
	)
	skin.hat = "533d2f" if deputy else skin.shirt
	skin.style = title
	skin.hair = "b19a70" if title in ["Burt", "June"] else "39281b"
	skin.scale.x = 1.19 if title in ["Burt", "Moe"] else 0.96
	if get_index() % 2:
		skin.flesh = "855842"
	skin.scale.y = randf_range(0.93, 1.06)
	add_child(skin)
	Art.sign(self, Vector3.UP * 2.12, title + "  •  ★" if deputy else title, 0.005).billboard = (
		BaseMaterial3D.BILLBOARD_ENABLED
	)


func prompt():
	return "Talk to " + title


func interact(_p):
	talk_count += 1
	if state in ["fight", "flee", "report"] or game.stars and deputy:
		game.say(title + "   /   BACK OFF!")
		return
	state = "talk"
	timer = 4
	game.chat(self, line if talk_count % 2 else "Jimmy, I got places to be.")


func react(source, damage = 0):
	if deputy:
		game.alert(position)
		return
	if hp <= 0:
		return
	if damage > 0:
		hp -= damage
		velocity = (position - source).normalized() * (8 if damage >= 30 else 4) + Vector3.UP * 2
		stun = 2.2 if hp <= 0 or damage >= 45 else 0.44
		skin.play("fall" if stun > 1 else "hit", stun)
	state = temper
	if damage == 0 and not deputy:
		state = ["report", "flee", temper].pick_random()
		if game.season.reputation > 4:
			state = "flee"
	timer = 8
	reported = false
	repath = 0


func cell(point):
	return Vector2i(roundi(point.x), roundi(point.z))


func route(destination):
	var grid = game.park.grid
	var dest = cell(destination)
	var start = cell(position)
	path.clear()
	if not grid.is_in_boundsv(start) or not grid.is_in_boundsv(dest):
		return
	if grid.is_point_solid(start) or grid.is_point_solid(dest):
		return
	var blocked = []
	var vehicle = game.player.vehicle if game.player.vehicle else game.truck
	for x in range(-3, 4):
		for z in range(-3, 4):
			var tile = cell(vehicle.position) + Vector2i(x, z)
			var local = vehicle.to_local(Vector3(tile.x, 0, tile.y))
			if (
				abs(local.x) < 1.55
				and abs(local.z) < 2.85
				and tile != start
				and tile != dest
				and grid.is_in_boundsv(tile)
				and not grid.is_point_solid(tile)
			):
				grid.set_point_solid(tile)
				blocked.append(tile)
	path = grid.get_point_path(start, dest)
	for tile in blocked:
		grid.set_point_solid(tile, false)
	if path.size() > 1:
		path.remove_at(0)


func _physics_process(dt):
	var player = game.player
	var dist = position.distance_to(player.position)
	timer -= dt
	cooldown -= dt
	repath -= dt
	stun -= dt
	if stun > 0:
		windup = 0.
		velocity = velocity.move_toward(Vector3.ZERO, dt * 14)
		move_and_slide()
		skin.animate(dt, 0)
		return
	if hp <= 0:
		hp = 80
		state = "flee"
	var speed = 1.2
	if deputy and game.stars >= (2 if self == game.backup else 1):
		state = "chase" if game.seen else "inspect"
		goal = player.position if game.seen else game.last_seen
		speed = game.balance.pursuit_speed + (game.stars - 1) * .8
		if dist < 1.65 and game.seen and (not player.vehicle or abs(player.vehicle.speed) < 1):
			game.arrest()
			return
	elif timer <= 0 or state in ["chase", "inspect"]:
		if state == "idle":
			state = "walk"
			var destination = home if int(game.clock / 60) % 2 == 0 else Vector3(16, 0, 7)
			goal = destination + Vector3(randf_range(-4, 4), 0, randf_range(-1, 1))
			timer = randf_range(5, 12)
		else:
			state = "idle"
			timer = randf_range(2, 5)
			if not deputy and game.weather.storm:
				state = "walk"
				goal = home
				timer = 7
		repath = 0
	if state != "fight":
		windup = 0.
	if state == "report":
		goal = position
		if timer < 7 and not reported:
			reported = true
			game.alert(player.position)
	elif state == "fight":
		goal = player.position
		speed = 3.4
		if dist < 1.65 and cooldown <= 0 and game.clear_line(position, goal):
			cooldown = 1.45
			skin.play("punch", 0.5)
			windup = .14
		if windup > 0:
			windup -= dt
			if windup <= 0 and dist < 1.65 and game.clear_line(position, goal):
				player.hurt(
					14, (player.position - position).normalized() * (8 if player.health < 50 else 5)
				)
	elif state == "flee":
		speed = 4.6
		goal = position + (position - player.position).normalized() * 5
		goal.x = clamp(goal.x, -50, 50)
		goal.z = clamp(goal.z, -34, 49)
	elif state in ["idle", "talk"]:
		goal = position
	var heading = Vector3.ZERO
	if position.distance_to(goal) > 0.74:
		if repath <= 0:
			repath = 0.45
			route(goal)
		if path.size():
			heading = Vector3(path[0].x, position.y, path[0].y) - position
			if heading.length() < 0.46:
				path.remove_at(0)
		elif game.clear_line(position, goal):
			heading = goal - position
	heading.y = 0
	velocity = heading.normalized() * speed
	velocity.y = -2
	move_and_slide()
	if state == "talk":
		heading = player.position - position
	if heading.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-heading.x, -heading.z), min(1, dt * 9))
	if state == "idle":
		rotation.y += sin(game.clock + get_index()) * dt * 0.35
	var travel = get_real_velocity()
	skin.animate(dt, Vector2(travel.x, travel.z).length() / skin.scale.y)
