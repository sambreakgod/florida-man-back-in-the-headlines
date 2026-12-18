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
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://" + id + ".png")


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	RenderingServer.render_loop_enabled = true
	if not "--park-test" in OS.get_cmdline_user_args():
		get_tree().quit(2)
		return
	seed(44)
	game = preload("res://game.tscn").instantiate()
	add_child(game)
	await snap("menu")
	game.ui.settings()
	check(game.ui.page == "settings", "open settings")
	game.ui.back()
	game.start(false)
	var p = game.player
	await ticks(10)
	check(
		p.skin.rig.get_bone_count() == 11 and p.skin.rig.get_child(0).skin.get_bind_count() == 11,
		"skeleton skin bindings"
	)
	check(
		game.audio.clips.size() == 6 and game.audio.clips.motor.get_length() >= .99,
		"sound generation"
	)
	await snap("home")
	await tap("forward", 41)
	check(p.position.z > 1.5, "walk from bedroom")
	await tap("jump")
	check(p.velocity.y > 0, "jump")
	await ticks(55)
	await tap("duck", 10)
	check(p.capsule.shape.height > 1.7, "stand after crouch")
	await tap("right", 17)
	await tap("forward", 69)
	await snap("street")
	await tap("left", 17)
	await tap("forward", 19)
	await tap("use")
	check(game.stage == 1, "talk to Burt")
	p.orbit(Vector2(PI / Controls.sensitivity, 0))
	await ticks(24)
	await tap("forward", 50)
	await tap("use")
	check(p.carried == game.bird, "pick up flamingo")
	p.orbit(Vector2(-PI / Controls.sensitivity, 0))
	await ticks(26)
	await tap("toss")
	await ticks(60)
	check(game.stage == 3 and "paradise" in game.articles, "throw into yard and unlock")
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
	await tap("jump", 35)
	await tap("use")
	check(not p.vehicle, "brake and exit")
	game.save_game()
	game.queue_free()
	await ticks(5)
	seed(44)
	game = preload("res://game.tscn").instantiate()
	add_child(game)
	game.start(true)
	check(
		game.stage == 3 and "paradise" in game.articles and game.truck.position.x > 7,
		"reload fresh scene"
	)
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
	check(pool.active, "pool challenge unlocked from checkpoint")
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
	check("pool" in game.articles and game.ui.page == "reveal", "land cone inside ring")
	game.ui.resume()
	game.save_game()
	game.queue_free()
	await ticks(5)
	game = preload("res://game.tscn").instantiate()
	add_child(game)
	game.start(true)
	await ticks(5)
	check(not game.pool.active and game.articles.size() == 7, "persist seventh story")
	print(failed, " failed")
	get_tree().quit(1 if failed else 0)
