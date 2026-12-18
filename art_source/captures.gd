extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	seed(44)
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.SAVE = "user://compare.cfg"
	game.start(false)
	game.ui.hud.hide()
	var p = game.player
	p.get_node("Pivot/Arm/Camera").set_cull_mask_value(2, false)
	var scenes = [
		["morning", Vector3(.4, .1, 6.35), -1.1, 8.0],
		["dusk", Vector3(.4, .1, 6.35), -1.1, 19.4],
		["marsh", Vector3(-13, .1, 33.3), PI, 16.0]
	]
	for row in scenes:
		game.weather.hour = row[3]
		p.position = row[1]
		p.yaw = row[2]
		p.pivot.rotation.y = p.yaw
		p.skin.rotation.y = p.yaw
		p.facing = -p.pivot.basis.z
		p.pitch = -.105
		p.arm.rotation.x = p.pitch
		await physics_frame
		await physics_frame
		await RenderingServer.frame_post_draw
		var name = ("before" if "before" in OS.get_cmdline_user_args() else "after") + "-" + row[0]
		root.get_texture().get_image().save_png("/tmp/" + name + ".png")
		print(name, " ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
