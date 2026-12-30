extends Node3D
const FIELDS = preload("res://wildlife.gd")
const LENSES = [54.0, 30.0, 16.0, 9.0]
var game
var wildlife
var lens = Camera3D.new()
var active = false
var exposing = false
var zoom = 1
var subject = ""
var quality = 0
var shots = {}
var preview = {}
var feedback = ""
var timer = 0.0
var ui
var frame
var status
var exposure
var hints


func setup(world):
	game = world
	wildlife = FIELDS.new()
	add_child(wildlife)
	add_child(lens)
	lens.near = .05
	lens.set_cull_mask_value(2, false)
	game.player.get_node("Pivot/Arm/Camera").make_current()
	ui = game.ui
	frame = Control.new()
	ui.add_child(frame)
	frame.hide()
	var ivory = Color("faedd6")
	var glass = Color("0b1f21e8")
	ui.rect(frame, 0, 0, 1280, 62, glass)
	ui.rect(frame, 0, 652, 1280, 68, glass)
	ui.label(frame, "GAZETTE    /    FIELD CAMERA", 37, 19, 18, ui.AMBER)
	exposure = ui.label(frame, "", 900, 19, 18)
	status = ui.label(frame, "", 38, 674, 18, ui.AMBER)
	hints = ui.label(frame, "", 780, 674, 18)
	for x in [-1, 1]:
		for y in [-1, 1]:
			var corner = Vector2(640 + x * 125, 360 + y * 91)
			ui.rect(frame, corner.x - 24 if x > 0 else corner.x, corner.y, 26, 3, ivory)
			ui.rect(frame, corner.x, corner.y - 23 if y > 0 else corner.y, 3, 26, ivory)
	ui.rect(frame, 638, 358, 4, 4, ivory)


func ready_to_shoot():
	var p = game.player
	return not (
		p.carried or p.vehicle or game.stars or p.stagger > 0 or p.dodging > 0 or p.cooldown > 0
	)


func visit():
	if not ready_to_shoot():
		return
	game.news.clear()
	move_to_pier()
	ui.resume()
	open()


func move_to_pier():
	var p = game.player
	p.position = FIELDS.BLIND + Vector3.UP * .13
	p.velocity = Vector3.ZERO
	p.yaw = PI
	p.pitch = -.206
	p.pivot.rotation.y = PI
	p.arm.rotation.x = p.pitch


func open():
	if not ready_to_shoot():
		game.say("Camera unavailable. Empty your hands and lose the sheriff first.")
		return
	var p = game.player
	active = true
	zoom = 1
	timer = 0
	lens.fov = LENSES[zoom]
	lens.position = p.position + Vector3.UP * (1.06 if p.crouched else 1.55)
	lens.rotation = Vector3(p.pitch, p.yaw, 0)
	lens.make_current()
	p.skin.hide()
	p.velocity = Vector3.ZERO
	ui.hud.hide()
	hints.text = (
		"%s  Zoom      %s  Shoot      %s  Close"
		% [Controls.hint("use"), Controls.hint("jump"), Controls.hint("photo")]
	)
	frame.show()
	refresh()


func close():
	if not active:
		return
	active = false
	frame.hide()
	var p = game.player
	p.get_node("Pivot/Arm/Camera").make_current()
	p.skin.show()
	ui.hud.visible = ui.page == "" and not ui.clean_view


func cycle_zoom(direction):
	zoom = posmod(zoom + direction, LENSES.size())
	lens.fov = LENSES[zoom]


func refresh():
	subject = ""
	quality = 0
	var centre = get_viewport().get_visible_rect().size * .5
	var best = 1.0
	for id in wildlife.animals:
		var point = wildlife.animals[id].global_position
		var dist = point.distance_to(lens.global_position)
		if dist > 17 or dist < 1.25 or lens.is_position_behind(point):
			continue
		var gap = (lens.unproject_position(point) - centre) / centre
		var error = Vector2(gap.x / .19, gap.y / .25).length()
		if error >= best:
			continue
		var ray = PhysicsRayQueryParameters3D.create(
			lens.global_position, point, 15, [game.player.get_rid()]
		)
		if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		var size = (
			{"gator": 2.2, "heron": 1.45, "turtle": .72}[id]
			/ (dist * 2 * tan(deg_to_rad(lens.fov) * .5))
		)
		quality = clampi(roundi(100 - error * 41 - abs(size - .65) * 65), 1, 100)
		best = error
		subject = id
	exposure.text = (
		"%d mm     •     %d / 3 ON FILE"
		% [roundi(24 / tan(deg_to_rad(lens.fov) * .5)), shots.size()]
	)
	status.text = "Aim at wildlife   /   Esc → Swamp assignment for a ride to the pier"
	if subject != "":
		status.text = (
			"%s    •    Shot %d/100    •    Best %d"
			% [FIELDS.NAMES[subject], quality, shots.get(subject, {}).get("score", 0)]
		)
	if timer > 0:
		status.text = feedback


func notify_camera(words):
	feedback = words
	timer = 1.65


func advance(dt):
	if exposing:
		return
	var p = game.player
	if not ready_to_shoot():
		close()
		return
	lens.rotation = Vector3(p.pitch, p.yaw, 0)
	timer -= dt
	if Input.is_action_just_pressed("use"):
		cycle_zoom(1)
	refresh()
	if Input.is_action_just_pressed("punch") or Input.is_action_just_pressed("jump"):
		shoot()


func shoot():
	if not active or exposing:
		return
	refresh()
	if subject == "":
		notify_camera("No subject in focus. Centre an animal in the brackets.")
		return
	if shots.has(subject) and shots[subject].score >= quality:
		notify_camera("Your previous shot scored higher or tied. Try a different zoom.")
		return
	if DisplayServer.get_name() == "headless":
		notify_camera("A display is required to capture photos.")
		return
	var id = subject
	var score = quality
	exposing = true
	frame.hide()
	get_tree().paused = true
	game.audio.cue("press")
	await RenderingServer.frame_post_draw
	var photo = get_viewport().get_texture().get_image()
	get_tree().paused = false
	exposing = false
	frame.show()
	if photo == null or photo.is_empty():
		notify_camera("Could not capture that frame. Try again.")
		return
	photo.resize(960, 540, Image.INTERPOLATE_LANCZOS)
	shots[id] = {"score": score, "jpg": Marshalls.raw_to_base64(photo.save_jpg_to_buffer(.89))}
	preview[id] = ImageTexture.create_from_image(photo)
	if id in game.articles:
		game.save_game()
		notify_camera("New best shot saved   •   %d / 100" % score)
	else:
		close()
		game.unlock(id)


func texture(id):
	if not shots.has(id):
		return null
	if not preview.has(id):
		var photo = Image.new()
		if photo.load_jpg_from_buffer(Marshalls.base64_to_raw(shots[id].jpg)) != OK:
			return null
		preview[id] = ImageTexture.create_from_image(photo)
	return preview[id]
