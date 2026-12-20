extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	seed(44)
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.SAVE = "user://motion_preview.cfg"
	game.start(false)
	root.size = Vector2i(640, 360)
	var p = game.player
	p.position = Vector3(-8, .022, 7)
	p.set_physics_process(false)
	p.hide()
	game.weather.hour = 10.35
	game.ui.hud.hide()
	game.set_physics_process(false)
	var camera = Camera3D.new()
	root.add_child(camera)
	camera.set_cull_mask_value(2, false)
	camera.make_current()
	camera.fov = 35
	var focus = Vector3(-11, 1.13, 7)
	for a in game.residents:
		a.set_physics_process(false)
		a.hide()
		a.rotation.y = -PI / 2
		a.timer = 5.
	var animals = game.press.wildlife
	animals.set_physics_process(false)
	var mower = game.fleet[3]
	mower.set_physics_process(false)
	var folder = "/tmp/gator-motion/"
	DirAccess.make_dir_recursive_absolute(folder)
	for frame in 120:
		var t = frame / 15.
		game.clock = t
		game.weather.advance(0)
		if frame < 42:
			for n in 3:
				var a = game.residents[n]
				a.show()
				a.state = "idle"
				a.timer = 2.81 - t
				a.position = Vector3(-11, .022, 7 + (n - 1) * 1.04)
				for sub in 4:
					a.skin.animate(1. / 60., 0.)
			camera.position = focus + Vector3(3.27 - .17 * t, .18, .3 - .21 * t)
			camera.look_at(focus)
		elif frame < 81:
			for a in game.residents:
				a.hide()
			var local = t - 2.8
			animals.age = 1.41 + local
			animals.update_poses()
			camera.position = animals.animals.heron.position + Vector3(3.18, .68, -2.07)
			camera.look_at(animals.animals.heron.position + Vector3(.22, .01, -.14))
		else:
			var local = t - 5.4
			if frame == 81:
				p.show()
				mower.interact(p)
			mower.speed = min(6., local * 5.)
			mower.turn = sin(3.5 * local) * .62
			mower.rotation.y = -PI * .5 - .16 * cos(3.5 * local)
			mower.position = Vector3(
				-26 + (local * local * 2.5 if local < 1.2 else 6 * local - 3.6),
				.03,
				7 - .24 * sin(local * 3.5)
			)
			p.position = mower.position
			mower.suspension.animate(mower, 1. / 15.)
			camera.position = p.position + Vector3(2.24 - .61 * local, 1.28, 3.72)
			camera.look_at(p.position + Vector3.UP * .91)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder + "%03d.png" % frame)
	quit()
