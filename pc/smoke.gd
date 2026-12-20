extends Node
var failed = 0
var game


func check(value, what):
	if not value:
		failed += 1
		push_error("FAIL " + what)
	else:
		print("PASS " + what)


func ticks(n):
	RenderingServer.render_loop_enabled = false
	for i in n:
		await get_tree().physics_frame


func tap(action, n = 1):
	Input.action_press(action)
	await ticks(n)
	Input.action_release(action)
	await ticks(2)


func snap(id):
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.render_loop_enabled = true
	if game.ui.page == "garage":
		# Render the showroom's SubViewport before reading its texture.
		await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://" + id + ".png")


func spawn_game():
	game = preload("res://game.tscn").instantiate()
	game.SAVE = (
		"user://test-headless.cfg" if DisplayServer.get_name() == "headless" else "user://test.cfg"
	)
	add_child(game)


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	RenderingServer.render_loop_enabled = true
	if not "--park-test" in OS.get_cmdline_user_args():
		get_tree().quit(2)
		return
	seed(44)
	spawn_game()
	await snap("menu")
	game.ui.settings()
	check(game.ui.page == "settings", "open settings")
	game.ui.back()
	game.start(false)
	# Keep the conversation fixture at home despite randomized resident schedules.
	game.residents[0].timer = 12
	var p = game.player
	await ticks(10)
	check(
		(
			p.skin.skeleton.get_bone_count() == 57
			and p.skin.skeleton.get_child(0).skin.get_bind_count() == 57
		),
		"skeleton skin bindings"
	)
	check(
		game.audio.clips.size() == 11 and game.audio.clips.motor.get_length() >= .99,
		"sound generation"
	)
	check(
		p.skin.skeleton.get_child(0).mesh.surface_get_array_index_len(0) < 120000,
		"optimized player geometry"
	)
	check(game.residents[0].skin.rig.get_bone_count() == 50, "resident detail rig")
	var clip = p.skin.run
	var root_track = p.skin.root_track
	var last = clip.track_get_key_count(root_track) - 1
	check(
		(
			clip.track_get_key_value(root_track, 0).distance_to(
				clip.track_get_key_value(root_track, last)
			)
			< .001
		),
		"in-place run loop"
	)
	await snap("home")
	var idle = p.skin.idle
	idle.delay = .01
	await ticks(3)
	check(idle.active, "standing still starts an idle")
	idle.elapsed = 1.0
	await tap("forward", 41)
	check(not idle.active and idle.weight == 0, "movement cancels the gesture")
	check(p.skin.mix > .45, "supplied run blends in during jog")
	check(p.position.z > 1.5, "walk from bedroom")
	await tap("jump")
	check(p.velocity.y > 0, "jump")
	await ticks(55)
	await tap("duck", 10)
	check(p.skin.mix == 0, "run fades out during crouch")
	check(p.capsule.shape.height > 1.7, "stand after crouch")
	await tap("right", 17)
	await tap("forward", 69)
	await snap("street")
	await tap("left", 17)
	await tap("forward", 19)
	await tap("use")
	check("Burt" in game.season.friends, "talk to Burt")
	p.orbit(Vector2(PI / Controls.sensitivity, 0))
	await ticks(24)
	await tap("forward", 50)
	await tap("use")
	check(p.carried == game.bird, "pick up flamingo")
	p.orbit(Vector2(-PI / Controls.sensitivity, 0))
	await ticks(26)
	await tap("toss")
	await ticks(60)
	check("paradise" in game.articles, "throw into yard and unlock")
	game.ui.reveal("paradise")
	await ticks(40)
	await snap("article")
	if game.ui.page == "reveal":
		var paper = game.ui.panel.get_child(0)
		check(
			paper.get_child(4).size.x <= 774 and paper.get_child(5).size.x <= 774,
			"article columns fit"
		)
	game.ui.resume()
	game.ui.book()
	check(game.ui.page == "book", "open scrapbook")
	game.ui.resume()
	p.position = Vector3(0, 0.12, 8.52)
	await ticks(5)
	await tap("kick")
	await ticks(17)
	check(game.residents[0].hp < 80, "land a kick")
	check(game.stars == 1, "wanted")
	var before = game.sheriff.position.distance_to(p.position)
	await ticks(48)
	check(game.sheriff.position.distance_to(p.position) < before, "sheriff pursues")
	await ticks(300)
	check("arrest" in game.articles, "arrest")
	game.ui.resume()
	p.position = Vector3(6, 0.1, 5.5)
	await ticks(3)
	await tap("use")
	check(p.vehicle == game.truck, "enter truck")
	await tap("forward", 55)
	check(game.truck.position.x > 7, "drive")
	check(
		game.truck.chassis.rotation.x > 0 and not is_zero_approx(game.truck.suspension.spin),
		"acceleration lifts nose and rotates wheels"
	)
	await tap("jump", 35)
	await tap("use")
	check(not p.vehicle, "brake and exit")
	game.save_game()
	await dispose_game()
	await ticks(5)
	seed(44)
	spawn_game()
	game.start(true)
	check("paradise" in game.articles and game.truck.position.x > 7, "reload fresh scene")
	p = game.player
	game.ui.pause_game()
	check(get_tree().paused, "pause game")
	game.ui.resume()
	p.position = Vector3(-2, 0.15, 2.6)
	p.yaw = PI
	p.pivot.rotation.y = PI
	await ticks(4)
	await tap("use")
	await ticks(22)
	check(p.carried and p.carried.kind == "box", "carry box")
	await tap("use")
	check(not p.carried, "drop box")
	for item in game.props:
		if item.kind in ["tyre", "trolley"] and not item.kind in game.articles:
			p.position = item.position + Vector3(0, 0.08, -1.25)
			p.position.y = 0.1
			await ticks(6)
			await tap("use")
			await ticks(25)
			await tap("toss")
			check(item.kind in game.articles, "throw " + item.kind)
			game.ui.resume()
	p.position = Vector3(2, 0.1, 2.7)
	await ticks(6)
	await tap("use")
	await ticks(22)
	game.residents[1].position = Vector3(2, 0.05, 7)
	game.residents[1].timer = 3
	await tap("toss")
	await ticks(40)
	check("hit" in game.articles, "thrown prop strikes resident")
	game.ui.resume()
	game.truck.position = Vector3(27, 0.1, 0)
	game.truck.rotation.y = -PI / 2
	p.position = Vector3(27, 0.08, -1.6)
	await ticks(5)
	await tap("use")
	await tap("forward", 120)
	check(game.truck.damage > 0 and "crash" in game.articles, "collision damage and article")
	check(game.articles.size() == 6, "six original clippings")
	game.ui.resume()
	game.respawn()
	var pool = game.pool
	check(pool.active, "pool available in free roam")
	p.position = Vector3(5, .1, 18.24)
	p.yaw = PI
	p.pivot.rotation.y = PI
	p.pitch = -.22
	await ticks(25)
	await tap("use")
	await ticks(22)
	check(p.carried == pool.cone and p.guide.visible, "carry competition cone with guide")
	p.orbit(Vector2(PI * .5 / Controls.sensitivity, 0))
	await ticks(25)
	await tap("toss")
	await ticks(182)
	check(
		pool.active and pool.cone.position.distance_to(pool.RACK) < .4, "miss returns cone to rack"
	)
	p.yaw = PI
	await ticks(25)
	await tap("use")
	await tap("right", 31)
	await ticks(22)
	check(
		p.guide.dots[0].visible and not p.guide.dots.back().visible, "throw guide stops at ground"
	)
	await snap("pool")
	await tap("toss")
	await ticks(90)
	check("pool" in game.articles and game.ui.page == "", "land cone inside ring")
	game.ui.resume()
	game.save_game()
	await dispose_game()
	await ticks(5)
	spawn_game()
	game.start(true)
	await ticks(5)
	check(game.pool.active and game.articles.size() == 7, "persist seventh story")
	await phase_three()
	await phase_four()
	await phase_five()
	await free_roam()
	await graphics()
	game.player.vehicle.exit(true)
	await ticks(70)
	test_idles()
	test_motion()
	await phase_ten()
	await phase_eleven()
	await phase_twelve()
	await dispose_game()
	await ticks(8)
	print(failed, " failed")
	get_tree().quit(1 if failed else 0)


func arrow(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await ticks(15)
	var v = game.player.velocity
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await ticks(8)
	return v


func phase_three():
	var p = game.player
	var s = game.season
	p.position = Vector3(0, .1, 0)
	p.yaw = 0
	p.pivot.rotation.y = 0
	await ticks(10)
	for code in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		var actual = await arrow(code)
		var expected = {
			KEY_UP: Vector3.FORWARD,
			KEY_DOWN: Vector3.BACK,
			KEY_LEFT: Vector3.LEFT,
			KEY_RIGHT: Vector3.RIGHT
		}[code]
		check(
			actual.dot(expected) > 1.2 and actual.length() < 2.1,
			"arrow walks " + OS.get_keycode_string(code)
		)
	game.ui.destinations()
	game.ui.travel("Mart")
	await ticks(3)
	check(game.marker.text.contains("MART"), "map waypoint")
	game.ui.travel("")
	p.position = Vector3(-2, .1, 5.3)
	await ticks(5)
	await tap("use")
	check(p.carried == s.parcel, "pick up delivery")
	p.position = Vector3(32, .1, 2)
	s.parcel.position = p.position + Vector3(0, 1, -1)
	await ticks(18)
	await tap("use")
	await ticks(65)
	check("parcel" in game.articles, "deliver box")
	game.ui.resume()
	var van = game.fleet[1]
	p.position = van.position + Vector3.RIGHT * 1.65
	await ticks(5)
	await tap("use")
	check(p.vehicle == van, "enter van")
	await tap("forward", 355)
	check("express" in game.articles, "drive van through three gates")
	game.ui.resume()
	game.respawn()
	p.position = Vector3(3, .1, 5.25)
	p.yaw = 0
	p.pivot.rotation.y = 0
	p.pitch = -.22
	await ticks(10)
	await tap("use")
	check(p.carried == s.bottle, "collect bottle")
	p.position = Vector3(-20, .1, 30)
	p.yaw = PI
	p.pivot.rotation.y = PI
	s.bottle.position = Vector3(-20, 1.2, 31)
	await ticks(25)
	check(
		p.skin.one_hand and p.skin.bottle_socket().distance_to(s.bottle.global_position) < .2,
		"bottle follows hand"
	)
	await tap("toss")
	await ticks(105)
	check("deposit" in game.articles, "swamp delivery")
	game.ui.resume()
	p.position = Vector3(-5, .1, 0)
	p.pivot.rotation.y = PI / 2
	p.yaw = PI / 2
	await tap("kick")
	await ticks(24)
	check("fence" in game.articles and game.park.broken.size() == 1, "shatter fence")
	game.ui.resume()
	game.respawn()
	p.position = Vector3(0, .1, 7)
	game.weather.hour = 13.5
	await ticks(5)
	await tap("jump")
	check(
		game.park.plants.flag.material.get_shader_parameter("wind").y > 0,
		"storm reaches cloth shader"
	)
	check(game.weather.rain.emitting and "storm" in game.articles, "storm jump")
	game.ui.resume()
	game.weather.hour = 22.5
	p.position = s.PLACES.Bar
	await ticks(3)
	check(game.weather.night and "bar" in game.articles, "night visit")
	game.ui.resume()
	await snap("night")
	p.position = Vector3(0, .1, 6)
	game.weather.hour = 8
	var victim = game.residents[0]
	victim.hp = 80
	victim.position = Vector3(0, .1, 7.5)
	victim.react(p.position, 48)
	await ticks(46)
	check(victim.skin.rig.get_bone_pose_position(0).y < .55, "ragdoll reaches ground")
	await ticks(105)
	check(victim.skin.rig.get_bone_pose_position(0).y > .78, "recover from knockdown")
	game.ui.book()
	await snap("standings")
	game.ui.flip(-1)
	check(game.ui.sheet == 0, "scrapbook pagination")
	game.ui.resume()
	game.alert(p.position)
	game.last_alert -= 2
	game.alert(p.position)
	game.last_alert -= 2
	game.alert(p.position)
	await ticks(3)
	check(game.stars == 3 and game.backup.state in ["chase", "inspect"], "backup and escalation")
	game.respawn()
	check(s.rank_place() <= 3, "fame standings")
	for actor in game.residents:
		if not actor.deputy:
			actor.interact(p)
	await ticks(3)
	check("mayor" in game.articles, "meet all five locals")
	game.ui.resume()
	p.position = s.PLACES.Scrap
	await ticks(3)
	check("junk" in game.articles, "scrap yard visit")
	game.ui.resume()
	p.position = Vector3(-22, .1, 43)
	await tap("duck", 5)
	check("bog" in game.articles, "marsh camouflage")
	game.ui.resume()
	for pair in [[game.props[1], s.SHOP, "chair"], [game.props[3], s.PLACES.Sheriff, "bin"]]:
		p.position = pair[1] + Vector3(0, .1, 1)
		pair[0].position = p.position + Vector3(0, 1, -1)
		pair[0].interact(p)
		await ticks(3)
		check(pair[2] in game.articles, "carry " + pair[2] + " to landmark")
		game.ui.resume()
		p.release(false)
	var sedan = game.fleet[2]
	sedan.position = Vector3(4, .1, 33)
	sedan.rotation.y = -PI / 2
	sedan.interact(p)
	await tap("back", 55)
	check("reverse" in game.articles, "reverse clipping")
	game.ui.resume()
	await tap("forward", 165)
	check("speed" in game.articles, "sedan speed clipping")
	game.ui.resume()
	game.respawn()
	p.position = Vector3(-38, .1, -19)
	p.pivot.rotation.y = -PI / 2
	p.yaw = -PI / 2
	Input.action_press("run")
	await tap("forward", 210)
	Input.action_release("run")
	check("runner" in game.articles, "three-second sprint")
	game.ui.resume()
	game.alert(p.position)
	p.position = Vector3(-47, .1, 48)
	await ticks(760)
	check("escape" in game.articles, "lose pursuit")
	game.ui.resume()
	check(game.articles.size() == 22 and s.rank_place() == 1, "all stories and annual title")
	game.save_game()
	await dispose_game()
	await ticks(20)
	spawn_game()
	game.start(true)
	await ticks(5)
	check(
		(
			game.articles.size() == 22
			and game.park.broken.size() == 1
			and game.season.rank_place() == 1
		),
		"reload phase three progress"
	)


func phase_four():
	var press = game.press
	var p = game.player
	game.ui.pause_game()
	game.ui.field_desk()
	check(game.ui.page == "desk" and press.shots.is_empty(), "open wildlife desk with empty album")
	game.stars = 1
	press.visit()
	check(not press.active and game.ui.page == "desk", "no escape by camera during pursuit")
	game.stars = 0
	press.visit()
	await ticks(5)
	check(press.active and press.lens.current and not p.skin.visible, "pier camera takes control")
	await snap("viewfinder")
	await tap("use")
	check(press.zoom == 2, "zoom in")
	p.pitch = .52
	await ticks(2)
	await tap("jump")
	check(press.shots.is_empty() and press.subject == "", "reject empty sky")
	await tap("photo")
	check(not press.active and p.skin.visible and game.ui.hud.visible, "restore movement and HUD")
	game.weather.hour = 9
	for id in press.FIELDS.NAMES:
		if not press.active:
			press.open()
		press.zoom = 1
		press.cycle_zoom({"gator": 0, "heron": 1, "turtle": 2}[id])
		var offset = press.wildlife.animals[id].global_position - press.lens.global_position
		p.yaw = atan2(-offset.x, -offset.z)
		p.pitch = asin(offset.normalized().y)
		await ticks(3)
		check(press.subject == id and press.quality > 40, "focus " + id)
		if DisplayServer.get_name() == "headless":
			continue
		RenderingServer.render_loop_enabled = true
		Input.action_press("jump")
		await get_tree().physics_frame
		await get_tree().physics_frame
		Input.action_release("jump")
		await RenderingServer.frame_post_draw
		await ticks(40)
		check(id in game.articles and press.texture(id) != null, "print " + id)
		await snap("news_" + id)
		game.ui.resume()
	if DisplayServer.get_name() == "headless":
		press.close()
		return
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	await ticks(4)
	game.ui.field_desk()
	await snap("album")
	check(
		game.articles.size() == 25 and game.press.shots.size() == 3,
		"restore 25 clippings and three photographs"
	)
	for id in game.press.FIELDS.NAMES:
		var texture = game.press.texture(id)
		check(texture and texture.get_width() == 960, "decode stored photo " + id)


func phase_five():
	game.ui.resume()
	game.ui.pause_game()
	game.stars = 1
	game.ui.start_fishing()
	check(not game.ui.fishing, "fishing blocked in pursuit")
	game.stars = 0
	game.ui.start_fishing()
	var f = game.ui.fishing
	await ticks(10)
	check(f.camera.current and get_tree().paused, "pier camera and paused park")
	await snap("casting")
	await tap("jump")
	check(absf(f.rod_rate) > .001, "rod bends on cast")
	check(f.state == f.FLIGHT, "cast with jump action")
	await ticks(36)
	await tap("jump")
	check(f.state == f.LOST, "early hook loses bait")
	f.advance(.5, true, true)
	f.advance(.1, true, true)
	f.advance(.6, false, false)
	f.advance(4, false, false)
	f.advance(1.5, false, false)
	check(f.state == f.LOST, "missed bite expires")
	for held in [true, false]:
		f.state = f.REEL
		f.tension = .5
		f.advance(2, false, held)
		check(f.state == f.LOST, "snap or slack " + str(held))
	f.finish()
	check(game.player.skin.visible and not get_tree().paused, "return from fishing")
	var before = game.articles.size()
	for i in 3:
		game.ui.pause_game()
		game.ui.start_fishing()
		f = game.ui.fishing
		f.advance((i + .5) / 3 / .62, true, true)
		f.advance(.6, false, false)
		f.advance(4, false, false)
		check(f.zone == i and f.state == f.BITE, "bite in zone " + str(i))
		f.advance(.1, true, true)
		for tick in 600:
			f.advance(1. / 60, false, f.tension < .62)
			if tick == 55 and i == 1:
				await snap("reeling")
			if f.state != f.REEL:
				break
		check(f.state == f.LANDED, "land " + f.IDS[i])
		f.advance(.5, true, true)
		check(
			game.articles.size() == before + i + 1 and game.ui.page == "reveal",
			"publish catch " + str(i)
		)
		game.ui.resume()
	game.ui.pause_game()
	game.ui.start_fishing()
	f = game.ui.fishing
	var record = game.records.boot
	f.mass = record * .5
	f.land()
	check(game.records.boot == record, "keep heavier catch")
	f.mass = record + .5
	f.land()
	f.finish()
	check(
		game.records.boot > record and game.articles.size() == before + 3,
		"improve without duplicate"
	)
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	check(
		(
			game.records.size() == 3
			and game.records.boot > record
			and game.articles.size() == before + 3
		),
		"reload catch records"
	)


func free_roam():
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(false)
	await ticks(3)
	check(not game.marker.visible and game.pool.active, "free roam with no forced waypoint")
	var c = game.crazy
	game.ui.pause_game()
	game.ui.change_outfit()
	game.ui.ride()
	check(
		game.player.skin.seated and game.player.skin.outfit.is_ancestor_of(game.crazy.dress),
		"seated player with outfit"
	)
	check(game.player.vehicle == game.fleet[3], "ride mower")
	game.press.wildlife.age = TAU / .39 - 2.15
	await tap("forward", 104)
	check("launch" in c.actions and c.burn > 0, "burning pier jump")
	await snap("jump5")
	await tap("forward", 27)
	check("gator" in c.actions and c.score() == 40 * 4 * 5 * 8 * 12, "mower dress fire gator combo")
	check("reptile" in c.matches, "classic stunt earns special edition")
	var score = c.score()
	c.add("launch")
	check(score == c.score(), "repeat stunt ignored")
	c.advance(13)
	check(c.best() == score and c.score() == 0, "file on timeout")
	game.ui.book()
	game.ui.read_story(c.last)
	await ticks(3)
	var sheet = game.ui.panel.get_child(0)
	check(
		sheet.get_child(3).size.x <= 924 and sheet.get_child(4).size.x <= 924,
		"combo headline and factors fit"
	)
	await snap("headline5")
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	check(game.crazy.best() == score and game.crazy.dressed, "reload crazy score")

	var fresh = game.crazy
	game.fleet[2].interact(game.player)
	fresh.add("reverse")
	check(fresh.score() == 10 * 4 * 2, "sedan and dress")
	fresh.advance(8)
	fresh.add("reverse")
	check(fresh.remaining < 5, "duplicate cannot extend time")
	for i in 3:
		fresh.collision(game.residents[i])
	check(fresh.remaining == 12 and fresh.score() == 10 * 4 * 2 * 4 * 9, "distinct crowd combo")
	fresh.file()
	check(fresh.best() == score and fresh.history.size() == 2, "keep personal best")


func dispose_game():
	# The dummy audio mixer runs on wall time even under --fixed-fps.
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	for channel in game.audio.channels + [game.audio.engine]:
		channel.stop()
		channel.stream = null
	# The mixer retires stopped playback on subsequent main-loop updates.
	# Let both clocks advance before unloading the WAV resources.
	for i in 8:
		OS.delay_msec(32)
		await ticks(1)
	game.queue_free()


func graphics():
	var camera = game.player.get_node("Pivot/Arm/Camera")
	await arrow(KEY_F2)
	check(
		not game.ui.hud.visible and not camera.get_cull_mask_value(2), "hide HUD and floating text"
	)
	await arrow(KEY_F2)
	check(game.ui.hud.visible and camera.get_cull_mask_value(2), "restore HUD and floating text")
	var prefs = Controls.prefs
	var high = prefs.get_value("video", "high", true)
	prefs.set_value("video", "high", false)
	game.ui.apply_video()
	check(
		not game.park.sun.shadow_enabled and get_viewport().scaling_3d_scale < 1,
		"performance preset"
	)
	prefs.set_value("video", "high", true)
	game.ui.apply_video()
	check(game.park.sun.shadow_enabled and get_viewport().scaling_3d_scale == 1, "high preset")
	prefs.set_value("video", "high", high)
	game.ui.apply_video()


func test_idles():
	var p = game.player
	var idle = p.skin.idle
	idle.reset()
	idle.bag.clear()
	var seen = []
	for i in 3:
		idle.delay = 0
		idle.advance(.6, true)
		seen.append(idle.index)
		idle.advance(.2, false)
	check(0 in seen and 1 in seen and 2 in seen, "every gesture appears before a repeat")
	var near = game.residents[0]
	var far = game.residents[1]
	p.position = Vector3(-11, .1, 6.9)
	near.position = p.position + Vector3.RIGHT
	far.position = p.position + Vector3.RIGHT * 8
	near.state = "idle"
	far.state = "idle"
	near.stun = 0
	game.ui.message_time = 0
	game.stars = 0
	var channel = game.audio.channel
	idle.bag = [2]
	idle.delay = 0
	idle.advance(3.5, true)
	p.skin.animate(.016, 0)
	var sk = p.skin.skeleton
	var wrist = sk.get_bone_global_pose(sk.find_bone("mixamorig_LeftHand"))
	var head = sk.get_bone_global_pose(sk.find_bone("mixamorig_Head"))
	check((p.skin.axes * (wrist.origin - head.origin)).y > .15, "stretch lifts hand above head")
	idle.advance(2.05, true)
	check(game.audio.channel == channel, "no premature audio")
	idle.advance(.04, true)
	idle.advance(.12, true)
	check(
		(
			game.audio.channels[channel].stream == game.audio.clips.fart
			and game.audio.channel == (channel + 1) % game.audio.channels.size()
		),
		"preview sound plays once on cue"
	)
	check(
		near.state == "talk" and far.state == "idle" and game.stars == 0,
		"only local witness responds without alert"
	)
	near.state = "fight"
	game.on_gesture(0)
	check(near.state == "fight", "gesture leaves combat intact")
	idle.advance(4, true)
	check(not idle.active and idle.delay >= 5, "gesture returns to rest")


func test_motion():
	var actor = game.residents[0]
	var body = actor.skin
	var rig = body.rig
	var mesh = rig.get_node("Body")
	check(mesh.skin.get_bind_count() == 50, "resident skin binds detail joints")
	actor.timer = 5
	actor.stun = 0
	actor.state = "report"
	body.remaining = 0
	for i in 40:
		body.animate(1. / 60, 0.)
	rig.force_update_all_bone_transforms()
	var wrist = rig.get_bone_global_pose(13).origin
	check(body.performance.phone.visible and wrist.y > 1.45, "caller raises phone to ear")
	check(
		(
			absf(rig.get_bone_pose_rotation(24).z) > .1
			and absf(rig.get_bone_pose_rotation(17).x) > .003
		),
		"gripping fingers and speech"
	)
	actor.state = "walk"
	# Measure the same part of a stride regardless of the previous AI route.
	body.gait.cycle = 0.
	var contacts = 0
	for i in 60:
		body.animate(1. / 60, 1.3)
		if body.footfall:
			contacts += 1
	check(contacts == 2 and not body.performance.phone.visible, "two footfalls and phone holstered")
	body.animate(1. / 60, 1.3, true)
	check(not body.footfall and body.gait.flight > 0, "no airborne step")
	var wildlife = game.press.wildlife
	wildlife.age = 2.58
	wildlife.update_poses()
	check(wildlife.neck.rotation.x < -2. and wildlife.splash.visible, "heron strikes water")
	wildlife.age = 3.
	wildlife.update_poses()
	check(absf(wildlife.wings[0][0].rotation.y) > .8, "heron opens wings")
	wildlife.age = 1.7
	wildlife.update_poses()
	check(
		wildlife.turtle_head.position.z > -.1 and wildlife.claw_roots[0].position.x > -.1,
		"slider pulls in head and legs"
	)
	var car = game.fleet[3]
	car.turn = .85
	car.speed = 8.
	var start = car.global_transform
	car.suspension.animate(car, .1)
	check(
		absf(car.wheels[0].basis.x.z) > .3 and absf(car.wheels[1].basis.x.z) < .001,
		"steering only on front axle"
	)
	check(
		car.chassis.rotation.z < 0. and car.global_transform == start,
		"body leans independently of physics root"
	)
	car.turn = 0
	car.speed = 0
	for i in 120:
		car.suspension.animate(car, 1. / 60)
	check(not car.suspension.moving(), "suspension settles")
	game.bird.spring_speed = 2.
	game.bird._physics_process(1. / 60)
	check(absf(game.bird.hinge.rotation.x) > .01, "flamingo neck flex")


func trick_shot(item, at, yaw, pitch, jump = true):
	var p = game.player
	p.position = at
	p.velocity = Vector3.ZERO
	p.yaw = yaw
	p.pitch = pitch
	p.pivot.rotation.y = yaw
	p.arm.rotation.x = pitch
	p.facing = -p.pivot.basis.z
	item.position = at + p.facing + Vector3.UP
	item.interact(p)
	await ticks(34)
	if jump:
		await tap("jump")
	await tap("toss")
	await ticks(74)


func phase_ten():
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(false)
	await ticks(5)
	var chapel = game.chapel
	var ui = game.ui
	var c = game.crazy
	var p = game.player
	ui.pause_game()
	ui.change_outfit()
	await snap("weddingmenu")
	ui.ride(true)
	var mower = p.vehicle
	check(mower == game.fleet[3] and mower.position == chapel.START, "wedding shortcut faces east")
	Input.action_press("forward")
	await ticks(100)
	await snap("wedding")
	await ticks(85)
	await snap("cake")
	await ticks(18)
	await snap("airborne")
	await ticks(76)
	Input.action_release("forward")
	await tap("jump", 80)
	check(
		"wedding" in c.actions and "clear" in c.actions and "frosting" not in c.actions,
		"clear the wedding cake"
	)
	check("divorce" in c.actions and "suite" in c.actions, "papers and honeymoon stop")
	check(c.score() == 40 * 4 * 5 * 6 * 8 * 10 * 7 * 9, "full honeymoon multiplier")
	check(c.matches == ["annulment", "parking", "mowed"], "stack three special editions")
	ui.book()
	ui.print_run()
	await ticks(32)
	await snap("weddingpage")
	check(c.last.get("edition", "") == "annulment" and c.remaining == 0, "print lead story now")
	check(
		"flaming dress" in c.last.headline and "leopard mower" in c.last.headline,
		"lead story reflects multiplier"
	)
	var record_score = c.best()
	ui.back()
	ui.archive()
	await ticks(3)
	await snap("specials")
	check(ui.page == "archive" and c.editions.size() == 3, "read newspaper collection")
	ui.read_story(c.editions.mowed, true)
	ui.back()
	check(ui.page == "archive", "return to collection")
	ui.resume()
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	p = game.player
	chapel = game.chapel
	c = game.crazy
	check(
		c.editions.size() == 3 and c.editions.mowed.score == record_score,
		"edition records persisted"
	)
	game.ui.pause_game()
	game.ui.ride(true)
	mower = p.vehicle
	mower.position = Vector3(-16., .1, -19.)
	await tap("back", 100)
	check("coldfeet" in c.matches, "reverse wedding")
	c.file()
	check(c.editions.mowed.score == record_score, "lower score keeps edition record")
	mower.position = Vector3(-24, .1, -19.)
	mower.velocity = Vector3.ZERO
	mower.speed = 0.
	mower.damage = 100
	await tap("forward", 225)
	check("icing" in c.matches and "clear" not in c.actions, "slow mower cuts cake")
	mower.exit(true)
	c.file()
	await ticks(5)
	check(not chapel.through_arch(Vector3(-22, 2, -13), Vector3(-20, 2, -13)), "miss outside arch")
	await trick_shot(chapel.bird, Vector3(-25, .08, -19), -PI / 2, -.22, false)
	check("bouquet" in c.matches and "airthrow" not in c.actions, "flamingo bouquet from ground")
	c.file()
	await trick_shot(game.props[2], Vector3(6, .08, 2.3), PI, -.35)
	check("valet" in c.matches, "jump throw hits pickup")
	c.file()
	await trick_shot(game.bird, Vector3(2, .08, 4.2), PI, -.24)
	check("birdshot" in c.matches, "airborne yard delivery")
	c.file()
	await trick_shot(game.pool.cone, Vector3(3, .08, 19.2), PI, -.54)
	check("poolside" in c.matches, "jump throw sinks pool cone")
	c.file()
	check(c.editions.size() == 9 and c.history.size() == 5, "archive outlives leaderboard")
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	c = game.crazy
	check(
		(
			c.editions.size() == 9
			and c.editions.has("poolside")
			and c.editions.mowed.score == record_score
		),
		"reload editions outside top five"
	)
	for action in ["punch", "kick", "throw", "post", "crash", "house"]:
		c.add(action)
	c.advance(.5)
	check(
		not c.add("escape") and c.actions.size() == c.LIMIT and c.remaining < c.WINDOW,
		"six stunts cap without extra time"
	)


func phase_eleven():
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(false)
	var c = game.crazy
	var p = game.player
	var m = game.market
	var ui = game.ui
	ui.pause_game()
	await snap("market_menu")
	ui.visit_market()
	await ticks(28)
	check(p.target == m.bird, "swap meet faces loose flamingo")
	await tap("use")
	await ticks(115)
	check(p.carried == m.bird and m.pending.is_empty(), "carry without starting a chain")
	await snap("market")
	await tap("toss")
	await ticks(35)
	await snap("juice")
	await ticks(58)
	await snap("pop")
	await ticks(106)
	await snap("boom")
	check(
		c.chain_length == 5 and c.score() == 2 * 7 * 5 * 8 * 6 * 9 * 16, "flamingo to five stalls"
	)
	check(
		"fruit_punch" in c.matches and "pink_chain" in c.matches and "market_day" in c.matches,
		"connected chain editions"
	)
	check(game.stars == 1, "one fireworks report per chain")
	ui.book()
	ui.print_run()
	await ticks(30)
	await snap("chain_article")
	ui.archive(true)
	await ticks(3)
	await snap("chain_archive")
	ui.resume()
	var printed = c.last
	check(
		(
			printed.get("chain", "") == "Flamingo → Melons → Fizz → Rockets → Fizz → Rockets"
			and "flamingo" in printed.headline
		),
		"front page carries the reaction path"
	)
	check(
		(
			not m.strike(m.stalls[0], Vector3.RIGHT, m.new_chain("kick", "melee"))
			and c.actions.is_empty()
		),
		"no scoring twice on spent stand"
	)
	var stand = m.stalls[0]
	p.position = stand.position + Vector3.UP * .15
	m.empty[stand] = .03
	await ticks(8)
	check(not stand.visible and stand.collision_layer == 0, "restock waits for player")
	p.position = m.START
	await ticks(132)
	check(stand.visible and stand.collision_layer == 1, "clear stall restocks")
	game.respawn()
	p.position = Vector3(-16.3, .08, 5.97)
	p.yaw = 0.
	p.pivot.rotation.y = 0.
	await ticks(15)
	await tap("kick", 126)
	check("kick_chain" in c.matches and c.chain_length == 3, "kick can start linked stalls")
	check(
		"airmail" in c.matches and not game.park.mailboxes[3].freeze, "fireworks send mail flying"
	)
	check("hot_sale" in c.matches and c.burn > 0, "fireworks ignite nearby Jimmy")
	c.file()
	game.respawn()
	c.burn = 0.
	var car = game.truck
	car.position = Vector3(16., .1, 38.)
	car.rotation = Vector3.ZERO
	car.interact(p)
	await tap("forward", 86)
	await tap("jump", 115)
	check(
		"motor_show" in c.matches and c.factors.get("Vehicle") == 15 and c.chain_length == 3,
		"pickup rams a soda stand"
	)
	car.exit(true)
	c.file()
	game.respawn()
	c.burn = 0.
	p.position = Vector3(3., .1, -21.37)
	p.yaw = 0.
	p.pivot.rotation.y = 0.
	await ticks(12)
	await tap("punch", 72)
	check(
		"melons" in c.actions and c.chain_length == 1 and "fruit_punch" not in c.matches,
		"sideways melon misses the next stall"
	)
	c.file()
	# File while the fuse is burning. The physical burst should still happen.
	p.position = Vector3(6., .1, -21.37)
	await ticks(10)
	await tap("kick", 19)
	check(m.stalls[15] in m.pending, "live fuse")
	c.file()
	await ticks(98)
	check(
		m.stalls[14] in m.empty and c.actions.is_empty() and c.chain_length == 0,
		"printed chains cannot score into a new run"
	)
	check(
		c.editions.size() == 7 and not "spare" in c.editions,
		"first seven editions without tyre relay"
	)
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	c = game.crazy
	check(
		c.editions.get("market_day", {}) == printed and c.editions.size() == 7,
		"reload seven editions with a five-place leaderboard"
	)
	check(
		game.market.empty.is_empty() and game.market.moving.is_empty(),
		"new park starts fully stocked"
	)
	game.ui.archive(true)
	game.ui.read_story(printed, true)
	game.ui.back()
	check(game.ui.page == "archive" and game.ui.chain_page, "return to chain collection")
	game.ui.resume()
	# Pick up the spare and walk it into the gap. Its landing is simulated.
	m = game.market
	p = game.player
	p.position = Vector3(-21., .1, 23.1)
	p.yaw = PI
	p.pivot.rotation.y = PI
	await ticks(20)
	await tap("use")
	check(p.carried == m.spare, "pick up swap meet spare")
	await tap("forward", 89)
	await ticks(28)
	await tap("use")
	await ticks(50)
	check(
		m.spare.position.distance_to(Vector3(-21., .15, 29.)) < .35 and m.moving.is_empty(),
		"drop tyre in the ring without scoring"
	)
	await snap("relay_setup")
	game.ui.pause_game()
	game.ui.visit_market()
	await ticks(24)
	await tap("use")
	await ticks(56)
	await tap("toss")
	await ticks(245)
	check(
		c.chain_length == 6 and c.score() == 967680 and "spare" in c.matches,
		"tyre bridges the sixth stand"
	)
	await snap("six_stands")
	c.file()
	check(
		c.Editions.CHAIN_STORIES.keys().all(func(id): return id in c.editions),
		"all eight chain stories collected"
	)
	game.ui.archive(true)
	await ticks(5)
	await snap("all_chain_stories")
	game.ui.resume()


func phase_twelve():
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(false)
	await ticks(6)
	var ui = game.ui
	var p = game.player
	var c = game.crazy
	for parked in game.fleet.slice(3):
		check(
			not parked.test_move(parked.global_transform, Vector3.ZERO),
			parked.title() + " parked clear of obstacles"
		)
	ui.pause_game()
	await snap("garage_menu")
	ui.open_garage()
	var g = ui.garage
	g.pick("look", "chicken")
	g.pick("ride", "rocket")
	g.pick("pad", "Chapel")
	await ticks(10)
	await snap("garage_chicken")
	check(
		c.look == "shorts" and not p.vehicle and g.rider.clothes.active == "chicken",
		"outfit preview separate from Jimmy"
	)
	g.toggle()
	await ticks(3)
	await snap("coop")
	g.apply(true)
	await ticks(9)
	var car = p.vehicle
	check(
		car == game.fleet[4] and p.skin.seated and p.skin.visible and c.look == "chicken",
		"seated in rocket trolley"
	)
	await tap("toss")
	await ticks(63)
	await snap("boost")
	check(car.speed > 16 and car.power.boost > 0, "trolley accelerates with rocket boost")
	await ticks(63)
	await snap("flight")
	await ticks(10)
	check("chicken_cake" in c.matches and c.score() == 26460000, "boosted chicken wedding jump")
	for i in 60:
		if car.position.x > 8.5:
			break
		await ticks(1)
	await tap("jump", 100)
	check("suite" in c.actions and c.score() == 1666980000, "park boosted trolley in honeymoon bay")
	await snap("trolley_stop")
	check(car.power.boost == 0 and car.speed == 0, "brake stops rocket")
	c.file()
	check(
		"honeymoon suite" in c.last.headline and c.last.edition == "chicken_cake",
		"lead headline reflects the parking finish"
	)
	car.exit()
	await ticks(15)
	check(p.vehicle == null and p.skin.visible and not p.skin.seated, "exit trolley")
	# Start the second combo without residual fire from the chapel.
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	await ticks(8)
	p = game.player
	ui = game.ui
	c = game.crazy
	check(
		c.look == "chicken" and p.skin.clothes.active == c.look and "chicken_cake" in c.editions,
		"restore chicken and cake edition"
	)
	ui.pause_game()
	ui.open_garage()
	g = ui.garage
	g.pick("ride", "throne")
	g.pick("look", "king")
	g.pick("pad", "Poolside")
	await ticks(8)
	await snap("garage_king")
	g.toggle()
	await ticks(3)
	await snap("regalia")
	g.apply(true)
	car = p.vehicle
	await ticks(5)
	check(car == game.fleet[5] and c.look == "king", "seated on porcelain throne")
	await tap("toss")
	await ticks(24)
	await snap("flush")
	check("royal_flush" in c.matches and c.score() == 5184000, "royal flush chain")
	var cd = car.power.cooldown
	await tap("toss")
	check(car.power.cooldown < cd and c.score() == 5184000, "flush recharge blocks repeat")
	await ticks(87)
	ui.book()
	ui.print_run()
	await ticks(24)
	await snap("royal_page")
	ui.archive(false, true)
	await ticks(4)
	await snap("rides_archive")
	ui.resume()
	check(not ui.can_start("rocket", "Poolside"), "occupied pad blocks another ride")
	await dispose_game()
	await ticks(4)
	spawn_game()
	game.start(true)
	await ticks(8)
	p = game.player
	ui = game.ui
	c = game.crazy
	ui.pause_game()
	ui.open_garage()
	g = ui.garage
	check(
		g.ride == "throne" and g.look == "king" and c.editions.has("royal_flush"),
		"restore garage choices and Royal flush"
	)
	g.pick("look", "chicken")
	ui.back()
	check(c.look == "king" and ui.page == "pause", "cancel preview without changing outfit")
	ui.open_garage()
	g = ui.garage
	g.pick("look", "chicken")
	g.apply(false)
	check(not p.vehicle and c.look == "chicken" and not get_tree().paused, "wear outfit on foot")
	await trick_shot(game.props[2], Vector3(6, .08, 2.3), PI, -.35)
	check(
		c.factors.get("Flight school") == 5 and "chicken_throw" in c.matches,
		"flying chicken throw on foot"
	)
	c.file()
	ui.pause_game()
	ui.open_garage()
	g = ui.garage
	g.pick("ride", "rocket")
	g.pick("pad", "Pier")
	g.apply(true)
	check(p.vehicle == game.fleet[4], "trolley starts at pier")
	await tap("toss", 70)
	check("waterfront" in c.matches and c.factors.get("Flight school") == 5, "boost off pier")
	await tap("jump", 94)
	c.file()
	if p.vehicle:
		p.vehicle.exit(true)
	await ticks(5)
	ui.launch_ride("throne", "Chapel")
	await tap("toss")
	check(not c.actions and p.vehicle.power.cooldown > 0, "missed flush has no points")
	p.vehicle.exit()
	await ticks(5)
	ui.pause_game()
	ui.open_garage()
	g = ui.garage
	g.pick("ride", "rocket")
	g.pick("pad", "Chapel")
	g.apply(true)
	check(ui.page == "garage" and p.vehicle == null, "blocked spot leaves preview open")
	g.pick("pad", "Poolside")
	g.apply(true)
	await ticks(5)
	await tap("toss", 48)
	check(
		"express" in c.matches and c.factors.get("Turbo stunt") == 7, "boosted trolley hits stall"
	)
	await tap("jump", 7)
	check(p.vehicle.power.boost == 0 and p.vehicle.power.cooldown > 0, "brake cuts boost early")
	c.file()
	check(
		c.Editions.RIDE_STORIES.keys().all(func(id): return id in c.editions),
		"file all seven garage stories"
	)
	# Let the remaining fuses settle before retiring the sound channels.
	await tap("jump", 95)
	await ticks(15)
