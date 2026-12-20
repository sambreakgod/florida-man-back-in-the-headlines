extends Control

var time = 0.


func _process(dt):
	time += dt
	queue_redraw()


func _draw():
	for i in 72:
		draw_rect(
			Rect2(562, i * 10, 718, 10), Color("436e73").lerp(Color("f8b364"), min(1, i / 47.0))
		)
	draw_circle(Vector2(939, 337), 167, Color("ffe3a0"))
	var rng = RandomNumberGenerator.new()
	rng.seed = 77
	for i in 96:
		draw_circle(Vector2(570 + i * 8, 493), rng.randf_range(8, 49), Color("5f6353"))
	draw_rect(Rect2(562, 490, 718, 230), Color("27484a"))
	for i in 126:
		draw_rect(
			Rect2(
				rng.randf_range(680, 1190),
				rng.randf_range(492, 718),
				rng.randf_range(7, 95),
				rng.randf_range(1, 4)
			),
			Color("dfa46780")
		)
	var dark = Color("10292a")
	for base in [Vector2(705, 240), Vector2(1209, 85)]:
		draw_line(base, base + Vector2(-85, 640), dark, 26)
		for i in 14:
			var v = Vector2.RIGHT.rotated(i * TAU / 14)
			var tip = base + v * rng.randf_range(115, 238) + Vector2.DOWN * 86
			tip += Vector2(6., 4.) * sin(.94 * time + base.x * .05 + i * .49)
			draw_colored_polygon(
				PackedVector2Array(
					[
						base,
						(base + tip) * 0.5 + v.orthogonal() * 22,
						tip,
						(base + tip) * 0.5 - v.orthogonal() * 19
					]
				),
				dark
			)
	draw_colored_polygon(
		PackedVector2Array(
			[
				Vector2(560, 515),
				Vector2(764, 590),
				Vector2(1033, 663),
				Vector2(1280, 560),
				Vector2(1280, 720),
				Vector2(560, 720)
			]
		),
		dark
	)
